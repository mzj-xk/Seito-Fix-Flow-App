import 'package:seito_fix_flow/features/auth/data/repositories/http_auth_repository.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/restore_session.dart';
import 'package:seito_fix_flow/features/work_order/data/realtime/work_order_socket.dart';
import 'package:seito_fix_flow/features/work_order/data/repositories/http_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';
import 'package:seito_fix_flow/shared/auth/session_store.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_config.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

/// Composition root: the only place that knows about Dio, HTTP and storage.
class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.workOrderRepository,
    required this.login,
    required this.logout,
    required this.restoreSession,
    required this.loadWorkOrders,
    required this.watchWorkOrders,
    required this.advanceWorkOrder,
  });

  factory AppDependencies.production({
    ApiConfig? config,
    ApiLogger? logger,
    SessionStore? sessionStore,
  }) {
    final log = logger ?? const ConsoleApiLogger();
    final store = sessionStore ?? SharedPreferencesSessionStore();
    final api = ApiClient.create(
      config: config ?? ApiConfig.fromEnvironment(),
      logger: log,
      tokenProvider: store.readToken,
    );

    final socket = WorkOrderSocket(
      url: (config ?? ApiConfig.fromEnvironment()).wsUrl,
      tokenProvider: store.readToken,
      logger: log,
    );

    final authRepository = HttpAuthRepository(api: api, sessionStore: store);
    final workOrderRepository = HttpWorkOrderRepository(api: api, socket: socket);

    return AppDependencies(
      authRepository: authRepository,
      workOrderRepository: workOrderRepository,
      login: Login(authRepository),
      logout: Logout(store, onLoggedOut: socket.disconnect),
      restoreSession: RestoreSession(authRepository, store),
      loadWorkOrders: LoadWorkOrders(workOrderRepository),
      watchWorkOrders: WatchWorkOrders(workOrderRepository),
      advanceWorkOrder: AdvanceWorkOrder(workOrderRepository),
    );
  }

  final AuthRepository authRepository;
  final WorkOrderRepository workOrderRepository;
  final Login login;
  final Logout logout;
  final RestoreSession restoreSession;
  final LoadWorkOrders loadWorkOrders;
  final WatchWorkOrders watchWorkOrders;
  final AdvanceWorkOrder advanceWorkOrder;
}
