import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_bloc.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_event.dart';
import 'package:seito_fix_flow/features/auth/bloc/auth_state.dart';
import 'package:seito_fix_flow/app/di.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/heartbeat.dart';
import 'package:seito_fix_flow/features/auth/views/login_page.dart';
import 'package:seito_fix_flow/features/parts/views/parts_page.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_list_page.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(
        login: dependencies.login,
        logout: dependencies.logout,
        heartbeat: Heartbeat(dependencies.authRepository),
        restoreSession: dependencies.restoreSession,
      )..add(const AuthSessionRestoreRequested()),
      child: _AuthGateBody(dependencies: dependencies),
    );
  }
}

class _AuthGateBody extends StatefulWidget {
  const _AuthGateBody({required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<_AuthGateBody> createState() => _AuthGateBodyState();
}

class _AuthGateBodyState extends State<_AuthGateBody>
    with WidgetsBindingObserver {
  late final AuthBloc _authBloc;
  late final StreamSubscription<void> _sessionExpirySubscription;
  Timer? _heartbeatTimer;

  @override
  void initState() {
    super.initState();
    _authBloc = context.read<AuthBloc>();
    WidgetsBinding.instance.addObserver(this);
    _sessionExpirySubscription = widget.dependencies.sessionExpiry.stream
        .listen((_) => _authBloc.add(const AuthSessionInvalidated()));
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => _authBloc.add(const AuthHeartbeatTicked()),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _authBloc.add(const AuthHeartbeatTicked());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartbeatTimer?.cancel();
    _sessionExpirySubscription.cancel();
    super.dispose();
  }

  void _openParts(BuildContext context) {
    final loadParts = widget.dependencies.loadParts;
    if (loadParts == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => PartsPage(loadParts: loadParts)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (_, current) => current is AuthSessionExpired,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.errorSessionReplaced)),
          );
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return switch (state) {
            AuthRestoring() => const _SplashView(),
            AuthSessionExpired() => const LoginPage(),
            AuthAuthenticated(:final user) => WorkOrderListPage(
              user: user,
              loadWorkOrders: widget.dependencies.loadWorkOrders,
              watchWorkOrders: widget.dependencies.watchWorkOrders,
              detailDependencies:
                  widget.dependencies.workOrderDetailDependencies,
              onOpenParts: widget.dependencies.loadParts == null
                  ? null
                  : () => _openParts(context),
              onLogout: () =>
                  context.read<AuthBloc>().add(const AuthLogoutRequested()),
            ),
            _ => const LoginPage(),
          };
        },
      ),
    );
  }
}

/// 启动页：只负责渲染「正在校验会话」，不含业务判断。
class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.appName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
