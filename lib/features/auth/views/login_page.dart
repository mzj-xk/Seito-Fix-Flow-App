import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/features/auth/widgets/login_view.dart';
import 'package:seito_fix_flow/shared/l10n/failure_l10n.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        if (state case AuthFailure(:final failure)) {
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
          onSubmit: (account, password) => context.read<AuthBloc>().add(
                AuthLoginSubmitted(account: account, password: password),
              ),
        );
      },
    );
  }
}
