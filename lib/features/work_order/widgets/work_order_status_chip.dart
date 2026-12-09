import 'package:flutter/material.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';

class WorkOrderStatusChip extends StatelessWidget {
  const WorkOrderStatusChip({super.key, required this.status});

  final WorkOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = _colorFor(status, colors);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        context.workOrderStatusLabel(status),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Color _colorFor(WorkOrderStatus status, AppThemeColors colors) =>
      switch (status) {
        WorkOrderStatus.pending => colors.warning,
        WorkOrderStatus.accepted ||
        WorkOrderStatus.enRoute ||
        WorkOrderStatus.onSite ||
        WorkOrderStatus.repairing =>
          colors.primary,
        WorkOrderStatus.waitingParts => colors.warning,
        WorkOrderStatus.awaitingCustomerConfirm => colors.info,
        WorkOrderStatus.completed => colors.success,
        WorkOrderStatus.cancelled => colors.textSecondary,
      };
}
