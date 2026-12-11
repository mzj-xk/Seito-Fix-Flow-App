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
import 'package:seito_fix_flow/features/work_order/domain/work_order_history_duration.dart';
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
  bool _partsSheetOpen = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WorkOrderDetailBloc, WorkOrderDetailState>(
      listenWhen: (previous, current) =>
          (current.photoRequest != null &&
              previous.photoRequest != current.photoRequest) ||
          (current.partsConfirmationRequested &&
              !previous.partsConfirmationRequested),
      listener: (context, state) {
        if (state.partsConfirmationRequested) {
          unawaited(_openPartsConfirmation(state));
        } else {
          unawaited(_openCamera(state));
        }
      },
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

  Future<void> _openPartsConfirmation(WorkOrderDetailState state) async {
    if (_partsSheetOpen) return;
    _partsSheetOpen = true;
    final parts = state.order.parts;
    final checked = <String>{};

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final allChecked = checked.length == parts.length;
          final colors = Theme.of(context).colorScheme;
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.72,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.inventory_2_outlined,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.workOrderPartsConfirmTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${state.order.jobNo} · ${state.order.customerName}',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.workOrderPartsConfirmHint,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: parts.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final part = parts[index];
                              final selected = checked.contains(part.partId);
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? colors.primaryContainer.withValues(
                                          alpha: 0.35,
                                        )
                                      : colors.surfaceContainerHighest
                                            .withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => setSheetState(() {
                                    if (selected) {
                                      checked.remove(part.partId);
                                    } else {
                                      checked.add(part.partId);
                                    }
                                  }),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        Checkbox(
                                          value: selected,
                                          onChanged: (_) => setSheetState(() {
                                            if (selected) {
                                              checked.remove(part.partId);
                                            } else {
                                              checked.add(part.partId);
                                            }
                                          }),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                part.nameFor(
                                                  Localizations.localeOf(
                                                    context,
                                                  ).toLanguageTag(),
                                                ),
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.bodyLarge,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${part.partNo} · × ${part.quantity} ${part.unit}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: colors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest.withValues(
                              alpha: 0.55,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '${checked.length} / ${parts.length}',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  allChecked
                                      ? context.l10n.workOrderPartsConfirmReady
                                      : context.l10n
                                            .workOrderPartsConfirmPending(
                                              parts.length - checked.length,
                                            ),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text(
                                context.l10n.workOrderPartsConfirmCancel,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                onPressed: allChecked
                                    ? () => Navigator.of(context).pop(true)
                                    : null,
                                child: Text(
                                  context.l10n.workOrderPartsConfirmAction,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    _partsSheetOpen = false;
    if (!mounted) return;
    final bloc = context.read<WorkOrderDetailBloc>();
    bloc.add(
      confirmed == true
          ? const WorkOrderPartsConfirmed()
          : const WorkOrderPartsConfirmationDismissed(),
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
              if (order.parts.isNotEmpty) ...[
                const SizedBox(height: Insets.lg),
                _PartsCard(order: order),
              ],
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

class _PartsCard extends StatelessWidget {
  const _PartsCard({required this.order});

  final WorkOrder order;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).toLanguageTag();
    final hkd = NumberFormat.currency(
      symbol: 'HK\$',
      decimalDigits: 2,
    ).format(order.estimatedPartsTotalHkd);
    final cny = NumberFormat.currency(
      symbol: '¥',
      decimalDigits: 2,
    ).format(order.estimatedPartsTotalCny);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.workOrderPartsTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: Insets.sm),
            for (final part in order.parts)
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('${part.nameFor(language)} · ${part.partNo}'),
                    ),
                    Text('× ${part.quantity} ${part.unit}'),
                  ],
                ),
              ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(hkd),
                const SizedBox(width: Insets.md),
                Text(cny),
              ],
            ),
          ],
        ),
      ),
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
  final duration = workOrderHistoryDuration(
    item: item,
    history: history,
    createdAt: createdAt,
  );
  if (duration == null) return null;

  final total = duration.inSeconds;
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
