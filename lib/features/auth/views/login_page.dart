import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/features/auth/widgets/login_view.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/l10n/failure_l10n.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _account = '';
  String _password = '';
  bool _dialogOpen = false;

  void _submit(String account, String password) {
    _account = account;
    _password = password;
    context.read<AuthBloc>().add(
      AuthLoginSubmitted(account: account, password: password),
    );
  }

  Future<void> _confirmTakeover() async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.loginAccountInUseTitle),
        content: Text(dialogContext.l10n.loginAccountInUseMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.loginTakeoverCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.loginTakeoverConfirm),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    if (confirmed == true && mounted) {
      context.read<AuthBloc>().add(
        AuthLoginSubmitted(
          account: _account,
          password: _password,
          takeover: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        if (state case AuthFailure(:final failure)) {
          if (failure.code == FailureCode.accountInUse) {
            unawaited(_confirmTakeover());
            return;
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.messageFor(failure.code))),
            );
        }
      },
      builder: (context, state) {
        return LoginView(
          isSubmitting: state is AuthSubmitting,
          onSubmit: _submit,
        );
      },
    );
  }
}
