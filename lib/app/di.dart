import 'package:seito_fix_flow/features/auth/data/repositories/http_auth_repository.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/login.dart';
import 'package:seito_fix_flow/features/parts/data/repositories/http_parts_repository.dart';
import 'package:seito_fix_flow/features/parts/domain/usecases/load_parts.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/logout.dart';
import 'package:seito_fix_flow/features/auth/domain/usecases/restore_session.dart';
import 'package:seito_fix_flow/features/work_order/data/realtime/work_order_socket.dart';
import 'package:seito_fix_flow/features/work_order/data/stores/parts_checklist_store.dart';
import 'package:seito_fix_flow/features/work_order/data/repositories/http_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/parts_checklist_store.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/upload_work_order_media.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/work_order_detail_dependencies.dart';
import 'package:seito_fix_flow/shared/auth/session_expiry.dart';
import 'package:seito_fix_flow/shared/auth/session_store.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_config.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

/// Composition root: the only place that knows about Dio, HTTP and storage.
class AppDependencies {
  AppDependencies({
    required this.authRepository,
    required this.workOrderRepository,
    required this.sessionExpiry,
    required this.login,
    required this.logout,
    required this.restoreSession,
    required this.loadWorkOrders,
    required this.watchWorkOrders,
    required this.workOrderDetailDependencies,
    this.loadParts,
    this.partsChecklistStore,
    ApiLogger? logger,
  }) : logger = logger ?? const ConsoleApiLogger();

  factory AppDependencies.production({
    ApiConfig? config,
    ApiLogger? logger,
    SessionStore? sessionStore,
  }) {
    final log = logger ?? const ConsoleApiLogger();
    final store = sessionStore ?? SharedPreferencesSessionStore();
    final sessionExpiry = SessionExpiryNotifier();
    final api = ApiClient.create(
      config: config ?? ApiConfig.fromEnvironment(),
      logger: log,
      tokenProvider: store.readToken,
      onUnauthenticated: sessionExpiry.notify,
    );

    final socket = WorkOrderSocket(
      onSessionRevoked: sessionExpiry.notify,
      url: (config ?? ApiConfig.fromEnvironment()).wsUrl,
      tokenProvider: store.readToken,
      logger: log,
    );

    final authRepository = HttpAuthRepository(api: api, sessionStore: store);
    final workOrderRepository = HttpWorkOrderRepository(
      api: api,
      socket: socket,
    );
    final partsRepository = HttpPartsRepository(api: api);
    final partsChecklistStore = SharedPreferencesPartsChecklistStore();

    return AppDependencies(
      authRepository: authRepository,
      workOrderRepository: workOrderRepository,
      sessionExpiry: sessionExpiry,
      login: Login(authRepository),
      logout: Logout(
        store,
        repository: authRepository,
        onLoggedOut: () async {
          socket.disconnect();
          // 换账号后不应看到上一个工程师的零件勾选。
          await partsChecklistStore.clearAll();
        },
      ),
      restoreSession: RestoreSession(authRepository, store),
      loadWorkOrders: LoadWorkOrders(workOrderRepository),
      watchWorkOrders: WatchWorkOrders(workOrderRepository),
      workOrderDetailDependencies: WorkOrderDetailDependencies(
        advanceWorkOrder: AdvanceWorkOrder(workOrderRepository),
        uploadWorkOrderMedia: UploadWorkOrderMedia(workOrderRepository),
        loadWorkOrderHistory: LoadWorkOrderHistory(workOrderRepository),
        partsChecklistStore: partsChecklistStore,
      ),
      loadParts: LoadParts(partsRepository),
      partsChecklistStore: partsChecklistStore,
      logger: log,
    );
  }

  final AuthRepository authRepository;
  final WorkOrderRepository workOrderRepository;
  final SessionExpiryNotifier sessionExpiry;
  final Login login;
  final Logout logout;
  final RestoreSession restoreSession;
  final LoadWorkOrders loadWorkOrders;
  final WatchWorkOrders watchWorkOrders;
  final WorkOrderDetailDependencies workOrderDetailDependencies;
  final LoadParts? loadParts;
  final PartsChecklistStore? partsChecklistStore;
  final ApiLogger logger;
}
