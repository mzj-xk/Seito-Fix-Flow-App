import 'package:flutter/material.dart';
import 'package:seito_fix_flow/features/auth/widgets/login_form.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';
import 'package:seito_fix_flow/shared/widgets/language_switcher.dart';
import 'package:seito_fix_flow/shared/widgets/theme_switcher.dart';

class LoginView extends StatelessWidget {
  const LoginView({
    super.key,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final bool isSubmitting;
  final void Function(String account, String password) onSubmit;

  Future<void> _showForgotPassword(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.loginForgotPasswordTitle),
        content: Text(dialogContext.l10n.loginForgotPasswordMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.l10n.commonClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.primary, colors.primaryPressed],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: Insets.sm,
                    right: Insets.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ThemeSwitcher(color: colors.textInverse),
                      LanguageSwitcher(
                        color: colors.textInverse,
                        showLabel: true,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(Insets.xl),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(Insets.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _BrandHeader(),
                              const SizedBox(height: Insets.xl),
                              LoginForm(
                                isSubmitting: isSubmitting,
                                onSubmit: onSubmit,
                                onForgotPassword: () =>
                                    _showForgotPassword(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Container(
          width: ControlSize.logo,
          height: ControlSize.logo,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(Radii.xl),
          ),
          child: Icon(
            Icons.handyman_outlined,
            size: ControlSize.iconLarge,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: Insets.lg),
        Text(
          context.l10n.loginTitle,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: Insets.sm),
        Text(
          context.l10n.loginSubtitle,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
