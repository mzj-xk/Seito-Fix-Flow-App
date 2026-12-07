import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_l10n.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_status_chip.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';

class WorkOrderDetailPage extends StatelessWidget {
  const WorkOrderDetailPage({super.key, required this.order});

  final WorkOrder order;

  @override
  Widget build(BuildContext context) {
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
