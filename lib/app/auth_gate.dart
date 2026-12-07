import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/auth/views/login_page.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_list_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.login});

  final Login? login;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(
        login: login ?? Login(const FakeAuthRepository()),
      ),
      child: const _AuthGateBody(),
    );
  }
}

class _AuthGateBody extends StatelessWidget {
  const _AuthGateBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return switch (state) {
          AuthAuthenticated(:final user) => WorkOrderListPage(
              user: user,
              onLogout: () => context
                  .read<AuthBloc>()
                  .add(const AuthLogoutRequested()),
            ),
          _ => const LoginPage(),
        };
      },
    );
  }
}
