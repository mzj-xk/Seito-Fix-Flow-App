import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';
import 'package:seito_fix_flow/shared/widgets/app_text_field.dart';
import 'package:seito_fix_flow/shared/widgets/primary_button.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.isSubmitting,
    required this.onSubmit,
    required this.onForgotPassword,
  });

  final bool isSubmitting;
  final void Function(String account, String password) onSubmit;
  final VoidCallback onForgotPassword;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _accountController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      _accountController.text = '0088001';
      _passwordController.text = '123456';
    }
  }

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isSubmitting) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    widget.onSubmit(_accountController.text.trim(), _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _accountController,
              label: l10n.loginAccountLabel,
              hint: l10n.loginAccountHint,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.errorAccountRequired
                  : null,
            ),
            const SizedBox(height: Insets.lg),
            AppTextField(
              controller: _passwordController,
              label: l10n.loginPasswordLabel,
              hint: l10n.loginPasswordHint,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword
                    ? l10n.loginShowPassword
                    : l10n.loginHidePassword,
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              validator: (value) {
                final password = value ?? '';
                if (password.isEmpty) return l10n.errorPasswordRequired;
                if (password.length < 6) return l10n.errorPasswordTooShort;
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.isSubmitting ? null : widget.onForgotPassword,
                child: Text(l10n.loginForgotPassword),
              ),
            ),
            const SizedBox(height: Insets.sm),
            PrimaryButton(
              label: l10n.loginButton,
              isLoading: widget.isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: Insets.lg),
            Text(
              l10n.loginDemoHint,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
