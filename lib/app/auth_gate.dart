import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/app/di.dart';
import 'package:seito_fix_flow/features/auth/views/login_page.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_list_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(
        login: dependencies.login,
        logout: dependencies.logout,
      ),
      child: _AuthGateBody(dependencies: dependencies),
    );
  }
}

class _AuthGateBody extends StatelessWidget {
  const _AuthGateBody({required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return switch (state) {
          AuthAuthenticated(:final user) => WorkOrderListPage(
              user: user,
              repository: dependencies.workOrderRepository,
              loadWorkOrders: dependencies.loadWorkOrders,
              watchWorkOrders: dependencies.watchWorkOrders,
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
