import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/captured_photo.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_state_machine.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/work_order_detail_dependencies.dart';
import 'package:seito_fix_flow/features/work_order/views/watermark_camera_page.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_l10n.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_status_chip.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/l10n/failure_l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';

class WorkOrderDetailPage extends StatelessWidget {
  const WorkOrderDetailPage({
    super.key,
    required this.order,
    required this.dependencies,
    required this.operator,
  });

  final WorkOrder order;
  final WorkOrderDetailDependencies dependencies;
  final User operator;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.workOrderDetailTitle)),
      body: WorkOrderDetailHost(
        order: order,
        operator: operator,
        dependencies: dependencies,
      ),
    );
  }
}

/// Bloc-aware detail host shared by the phone route and the tablet right pane.
class WorkOrderDetailHost extends StatelessWidget {
  const WorkOrderDetailHost({
    super.key,
    required this.order,
    required this.operator,
    required this.dependencies,
  });

  final WorkOrder order;
  final User operator;
  final WorkOrderDetailDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkOrderDetailBloc(
        order: order,
        advanceWorkOrder: dependencies.advanceWorkOrder,
        uploadMedia: dependencies.uploadWorkOrderMedia,
        loadHistory: dependencies.loadWorkOrderHistory,
      )..add(const WorkOrderDetailHistoryRequested()),
      child: _WorkOrderDetailBody(operator: operator),
    );
  }
}

class _WorkOrderDetailBody extends StatefulWidget {
  const _WorkOrderDetailBody({required this.operator});

  final User operator;

  @override
  State<_WorkOrderDetailBody> createState() => _WorkOrderDetailBodyState();
}

class _WorkOrderDetailBodyState extends State<_WorkOrderDetailBody> {
  bool _cameraOpen = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WorkOrderDetailBloc, WorkOrderDetailState>(
      listenWhen: (previous, current) =>
          current.photoRequest != null &&
          previous.photoRequest != current.photoRequest,
      listener: (context, state) => unawaited(_openCamera(state)),
      child: BlocConsumer<WorkOrderDetailBloc, WorkOrderDetailState>(
        listenWhen: (previous, current) =>
            current.failure != null && previous.failure != current.failure,
        listener: (context, state) {
          final failure = state.failure;
          if (failure == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.messageFor(failure.code))),
            );
        },
        builder: (context, state) => _DetailView(state: state),
      ),
    );
  }

  Future<void> _openCamera(WorkOrderDetailState state) async {
    final request = state.photoRequest;
    if (request == null || _cameraOpen) {
      return;
    }
    _cameraOpen = true;

    CapturedPhoto? photo;
    try {
      photo = await Navigator.of(context).push<CapturedPhoto>(
        MaterialPageRoute<CapturedPhoto>(
          builder: (_) => WatermarkCameraPage(
            order: state.order,
            scene: request.scene,
            operator: widget.operator,
          ),
        ),
      );
    } finally {
      _cameraOpen = false;
    }

    if (!mounted) return;
    final bloc = context.read<WorkOrderDetailBloc>();
    if (photo == null) {
      bloc.add(const WorkOrderPhotoCancelled());
    } else {
      bloc.add(
        WorkOrderPhotoCaptured(
          bytes: photo.bytes,
          capturedAt: photo.capturedAt,
        ),
      );
    }
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.state});

  final WorkOrderDetailState state;

  @override
  Widget build(BuildContext context) {
    final order = state.order;
    final textTheme = Theme.of(context).textTheme;
    final contact = order.contactName.isEmpty
        ? order.contactPhone
        : '${order.contactName} · ${order.contactPhone}';

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(Insets.lg),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Insets.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: Insets.xs,
                        runSpacing: Insets.xs,
                        children: [
                          Text(order.jobNo, style: textTheme.headlineSmall),
                          _CopyButton(value: order.jobNo),
                          WorkOrderStatusChip(status: order.status),
                        ],
                      ),
                      const SizedBox(height: Insets.lg),
                      _DetailRow(
                        label: context.l10n.workOrderCustomer,
                        value: order.customerName,
                        emphasize: true,
                      ),
                      _DetailRow(
                        label: context.l10n.workOrderContact,
                        value: contact,
                        callable: order.contactPhone.trim().isNotEmpty,
                        copyable: true,
                        copyValue: order.contactPhone,
                      ),
                      _DetailRow(
                        label: context.l10n.workOrderAddress,
                        value: order.address,
                        copyable: true,
                      ),
                      _DetailRow(
                        label: context.l10n.workOrderServiceType,
                        value: context.workOrderServiceTypeLabel(
                          order.serviceType,
                        ),
                      ),
                      _DetailRow(
                        label: context.l10n.workOrderScheduledAt,
                        value: DateFormat(
                          'yyyy-MM-dd HH:mm',
                        ).format(order.scheduledAt),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Insets.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Insets.xl),
                  child: _DetailRow(
                    label: context.l10n.workOrderSummary,
                    value: order.summary,
                  ),
                ),
              ),
              const SizedBox(height: Insets.lg),
              _TimelineCard(state: state),
            ],
          ),
        ),
        _ActionBar(state: state),
      ],
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.state});

  final WorkOrderDetailState state;

  @override
  Widget build(BuildContext context) {
    final action = WorkOrderStateMachine.primaryActionFor(state.order.status);
    if (action == null) return const SizedBox.shrink();

    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => context.read<WorkOrderDetailBloc>().add(
                      WorkOrderActionPressed(action),
                    ),
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.workOrderActionLabel(action)),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.copyable = false,
    this.callable = false,
    this.copyValue,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool copyable;
  final bool callable;
  final String? copyValue;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = emphasize ? textTheme.titleMedium : textTheme.bodyLarge;

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: Insets.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: valueStyle?.copyWith(
                    color: colors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
              if (callable) ...[
                const SizedBox(width: Insets.sm),
                _CallButton(value: copyValue ?? value),
              ],
              if (copyable) ...[
                const SizedBox(width: Insets.sm),
                _CopyButton(value: copyValue ?? value),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.workOrderCall,
      onPressed: () => _dialPhone(context, value),
      icon: const Icon(Icons.phone_outlined, size: 20),
    );
  }
}

Future<void> _dialPhone(BuildContext context, String value) async {
  final phone = value.replaceAll(RegExp(r'\s+'), '');
  if (phone.isEmpty) return;
  try {
    final launched = await launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) _showDialError(context);
  } catch (_) {
    if (context.mounted) _showDialError(context);
  }
}

void _showDialError(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.l10n.workOrderCallFailed)));
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.commonCopy,
      onPressed: () => _copyToClipboard(context, value),
      icon: const Icon(Icons.copy, size: 20),
    );
  }
}

Future<void> _copyToClipboard(BuildContext context, String value) async {
  await Clipboard.setData(ClipboardData(text: value));
  if (!context.mounted) return;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.l10n.commonCopied)));
}

String? _historyDuration(
  BuildContext context,
  List<WorkOrderHistoryItem> history,
  WorkOrderHistoryItem item,
  DateTime? createdAt,
) {
  final index = history.indexOf(item);
  if (index < 0) return null;
  final previous = index == 0 ? createdAt : history[index - 1].createdAt;
  if (previous == null) return null;

  final rawSeconds = item.createdAt.difference(previous).inSeconds;
  final total = rawSeconds < 0 ? 0 : rawSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  final parts = <String>[
    if (hours > 0) context.l10n.workOrderDurationHours(hours),
    if (minutes > 0) context.l10n.workOrderDurationMinutes(minutes),
    if (seconds > 0 || (hours == 0 && minutes == 0))
      context.l10n.workOrderDurationSeconds(seconds),
  ];
  return context.l10n.workOrderDuration(parts.join());
}

/// 状态时间线：只渲染 state，不含业务判断。
class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.state});

  final WorkOrderDetailState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.workOrderTimeline,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: Insets.md),
            if (state.isHistoryLoading)
              const Center(child: CircularProgressIndicator())
            else if (state.historyFailure != null)
              Text(
                context.messageFor(state.historyFailure!.code),
                style: textTheme.bodyMedium?.copyWith(color: colors.danger),
              )
            else if (state.history.isEmpty)
              Text(
                context.l10n.workOrderTimelineEmpty,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              )
            else
              ...state.history.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isLast = index == state.history.length - 1;
                final duration = _historyDuration(
                  context,
                  state.history,
                  item,
                  state.order.createdAt,
                );
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : Insets.md),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 20,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: workOrderStatusColor(
                                      item.toStatus,
                                      colors,
                                    ),
                                  ),
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: colors.divider,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: Insets.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      context.workOrderActionLabelByName(
                                        item.action,
                                      ),
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    DateFormat(
                                      'MM-dd HH:mm',
                                    ).format(item.createdAt),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${context.workOrderStatusLabel(item.fromStatus)} → '
                                '${context.workOrderStatusLabel(item.toStatus)}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              if (duration != null)
                                Text(
                                  duration,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              if (item.operatorName != null ||
                                  item.remark != null)
                                Text(
                                  [
                                    if (item.operatorName != null)
                                      item.operatorName!,
                                    if (item.remark != null) item.remark!,
                                  ].join(' · '),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
