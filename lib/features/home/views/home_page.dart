import 'package:flutter/material.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';
import 'package:seito_fix_flow/shared/widgets/language_switcher.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final User user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.homeTitle),
        actions: [
          const LanguageSwitcher(),
          TextButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout, size: ControlSize.icon),
            label: Text(context.l10n.homeLogout),
          ),
          const SizedBox(width: Insets.sm),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Insets.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: ControlSize.logo,
                  height: ControlSize.logo,
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(Radii.xl),
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: ControlSize.iconLarge,
                    color: colors.success,
                  ),
                ),
                const SizedBox(height: Insets.lg),
                Text(
                  context.l10n.homeWelcome(user.name),
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: Insets.xl),
                Text(
                  context.l10n.homeEmptyTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: Insets.xs),
                Text(
                  context.l10n.homeEmptySubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
