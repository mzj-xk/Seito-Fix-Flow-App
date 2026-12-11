import 'package:flutter/material.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_filter.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';

class WorkOrderFilterBar extends StatelessWidget {
  const WorkOrderFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final WorkOrderFilter selected;
  final ValueChanged<WorkOrderFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: Insets.sm,
      ),
      child: Row(
        children: [
          for (final filter in WorkOrderFilter.values) ...[
            ChoiceChip(
              label: Text(context.workOrderFilterLabel(filter)),
              selected: filter == selected,
              showCheckmark: false,
              selectedColor: colors.primary,
              backgroundColor: colors.surface,
              side: BorderSide(
                color: filter == selected ? colors.primary : colors.border,
              ),
              labelStyle: TextStyle(
                color: filter == selected
                    ? colors.textInverse
                    : colors.textRegular,
                fontWeight: FontWeight.w500,
              ),
              onSelected: (_) => onChanged(filter),
            ),
            if (filter != WorkOrderFilter.values.last)
              const SizedBox(width: Insets.sm),
          ],
        ],
      ),
    );
  }
}
