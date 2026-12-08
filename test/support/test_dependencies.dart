import 'package:seito_fix_flow/app/di.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/restore_session.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';

import 'fake_auth_repository.dart';
import 'fake_work_order_repository.dart';
import 'in_memory_session_store.dart';

/// Wiring for widget tests: same graph as production, fake IO at the edges.
AppDependencies testDependencies({
  Duration delay = Duration.zero,
  FakeAuthRepository? authRepository,
  FakeWorkOrderRepository? workOrderRepository,
  InMemorySessionStore? session,
}) {
  final auth = authRepository ?? FakeAuthRepository(delay: delay);
  final orders = workOrderRepository ?? FakeWorkOrderRepository(delay: delay);
  final store = session ?? InMemorySessionStore();

  return AppDependencies(
    authRepository: auth,
    workOrderRepository: orders,
    login: Login(auth),
    logout: Logout(store),
    restoreSession: RestoreSession(auth, store),
    loadWorkOrders: LoadWorkOrders(orders),
    watchWorkOrders: WatchWorkOrders(orders),
    advanceWorkOrder: AdvanceWorkOrder(orders),
  );
}
