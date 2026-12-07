import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_state_machine.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_l10n.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_status_chip.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/l10n/failure_l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';

class WorkOrderDetailPage extends StatelessWidget {
  const WorkOrderDetailPage({
    super.key,
    required this.order,
    required this.repository,
  });

  final WorkOrder order;
  final WorkOrderRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkOrderDetailBloc(
        order: order,
        advanceWorkOrder: AdvanceWorkOrder(repository),
      ),
      child: const _WorkOrderDetailBody(),
    );
  }
}

class _WorkOrderDetailBody extends StatelessWidget {
  const _WorkOrderDetailBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkOrderDetailBloc, WorkOrderDetailState>(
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
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.state});

  final WorkOrderDetailState state;

  @override
  Widget build(BuildContext context) {
    final order = state.order;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.workOrderDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Insets.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(order.jobNo, style: textTheme.titleLarge),
                      ),
                      WorkOrderStatusChip(status: order.status),
                    ],
                  ),
                  const SizedBox(height: Insets.lg),
                  _DetailRow(
                    label: context.l10n.workOrderCustomer,
                    value: order.customerName,
                  ),
                  _DetailRow(
                    label: context.l10n.workOrderAddress,
                    value: order.address,
                  ),
                  _DetailRow(
                    label: context.l10n.workOrderScheduledAt,
                    value: DateFormat('yyyy-MM-dd HH:mm').format(
                      order.scheduledAt,
                    ),
                  ),
                  _DetailRow(
                    label: context.l10n.workOrderStatusLabel,
                    value: context.workOrderStatusLabel(order.status),
                  ),
                  _DetailRow(
                    label: context.l10n.workOrderSummary,
                    value: order.summary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ActionBar(state: state),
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
            height: ControlSize.button,
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => context
                      .read<WorkOrderDetailBloc>()
                      .add(WorkOrderActionPressed(action)),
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
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}
