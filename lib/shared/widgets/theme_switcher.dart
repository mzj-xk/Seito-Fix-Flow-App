import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_cubit.dart';

class ThemeSwitcher extends StatelessWidget {
  const ThemeSwitcher({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeModeCubit>().state == ThemeMode.dark;
    return IconButton(
      tooltip: isDark
          ? context.l10n.themeSwitchToLight
          : context.l10n.themeSwitchToDark,
      onPressed: () => context.read<ThemeModeCubit>().toggle(),
      icon: Icon(
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        color: color,
      ),
    );
  }
}
