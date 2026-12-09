import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../support/fake_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/upload_work_order_media.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/work_order_detail_dependencies.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_detail_page.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_list_page.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';
import 'package:seito_fix_flow/shared/theme/app_theme.dart';

import '../../../support/fake_locale_storage.dart';

const _user = User(id: 'E001', name: 'Mike Mai', role: UserRole.engineer);

class _EmptyRepository extends FakeWorkOrderRepository {
  _EmptyRepository() : super(delay: Duration.zero);

  @override
  Future<List<WorkOrder>> loadWorkOrders() async => [];
}

class _CountingRepository extends FakeWorkOrderRepository {
  _CountingRepository() : super(delay: Duration.zero);

  int calls = 0;

  @override
  Future<List<WorkOrder>> loadWorkOrders() {
    calls++;
    return super.loadWorkOrders();
  }
}

FakeWorkOrderRepository _repository() =>
    FakeWorkOrderRepository(delay: Duration.zero);

Widget _app({
  LoadWorkOrders? loadWorkOrders,
  required WorkOrderRepository repository,
}) {
  final detailDependencies = WorkOrderDetailDependencies(
    advanceWorkOrder: AdvanceWorkOrder(repository),
    uploadWorkOrderMedia: UploadWorkOrderMedia(repository),
    loadWorkOrderHistory: LoadWorkOrderHistory(repository),
  );
  return BlocProvider<LocaleCubit>(
    create: (_) => LocaleCubit(FakeLocaleStorage()),
    child: BlocBuilder<LocaleCubit, Locale?>(
      builder: (context, locale) => MaterialApp(
        theme: AppTheme.light(),
        locale: locale ?? const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WorkOrderListPage(
          user: _user,
          onLogout: () {},
          loadWorkOrders: loadWorkOrders ?? LoadWorkOrders(repository),
          detailDependencies: detailDependencies,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders the mock work orders', (tester) async {
    final repository = _repository();
    await tester.pumpWidget(
      _app(
        repository: repository,
        loadWorkOrders: LoadWorkOrders(repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Mike Mai'), findsOneWidget);
    expect(find.text('WO-2026-001'), findsOneWidget);
    expect(find.text('Cafe de Coral (Central)'), findsOneWidget);
  });

  testWidgets('filters pending work orders', (tester) async {
    final repository = _repository();
    await tester.pumpWidget(
      _app(
        repository: repository,
        loadWorkOrders: LoadWorkOrders(repository),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Pending'));
    await tester.pumpAndSettle();

    expect(find.text('WO-2026-001'), findsOneWidget);
    expect(find.text('WO-2026-002'), findsOneWidget);
    expect(find.text('WO-2026-003'), findsNothing);
  });

  testWidgets('shows the empty state', (tester) async {
    await tester.pumpWidget(
      _app(
        repository: _repository(),
        loadWorkOrders: LoadWorkOrders(_EmptyRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No work orders'), findsOneWidget);
  });

  testWidgets('opens the detail page', (tester) async {
    final repository = _repository();
    await tester.pumpWidget(
      _app(
        repository: repository,
        loadWorkOrders: LoadWorkOrders(repository),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cafe de Coral (Central)'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkOrderDetailPage), findsOneWidget);
    expect(find.text('Work Order'), findsOneWidget);
  });

  testWidgets('reloads the list when pulled down', (tester) async {
    final repository = _CountingRepository();
    await tester.pumpWidget(
      _app(
        repository: repository,
        loadWorkOrders: LoadWorkOrders(repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.calls, 1);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
  });
}
