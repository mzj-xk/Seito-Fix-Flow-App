import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/app/home_shell.dart';
import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';
import 'package:seito_fix_flow/features/parts/domain/repositories/parts_repository.dart';
import 'package:seito_fix_flow/features/parts/domain/usecases/load_parts.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/upload_work_order_media.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/work_order_detail_dependencies.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';
import 'package:seito_fix_flow/shared/theme/app_theme.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_cubit.dart';

import '../support/fake_locale_storage.dart';
import '../support/fake_theme_mode_storage.dart';
import '../support/fake_work_order_repository.dart';

const _user = User(
  id: 'u-1',
  name: 'Mike Mai',
  role: UserRole.engineer,
  employeeCode: '0088001',
);

class _FakePartsRepository implements PartsRepository {
  @override
  Future<List<Part>> loadParts({String keyword = ''}) async => const [
    Part(
      id: 'p-1',
      partNo: 'K404-00007A',
      nameEn: 'Thermal print head',
      nameZhCn: '热敏打印头',
      nameZhTw: '熱敏打印頭',
      priceHkd: 1280.5,
      priceCny: 1180,
      stockQuantity: 12,
      unit: 'pcs',
      category: 'printer',
      isActive: true,
    ),
  ];
}

Widget _app(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final orders = FakeWorkOrderRepository(delay: Duration.zero);
  return MultiBlocProvider(
    providers: [
      BlocProvider<LocaleCubit>(
        create: (_) => LocaleCubit(FakeLocaleStorage()),
      ),
      BlocProvider<ThemeModeCubit>(
        create: (_) => ThemeModeCubit(FakeThemeModeStorage()),
      ),
    ],
    child: BlocBuilder<LocaleCubit, Locale?>(
      builder: (context, locale) => MaterialApp(
        theme: AppTheme.light(),
        locale: locale ?? const Locale('zh', 'CN'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeShell(
          user: _user,
          onLogout: () {},
          loadWorkOrders: LoadWorkOrders(orders),
          watchWorkOrders: WatchWorkOrders(orders),
          detailDependencies: WorkOrderDetailDependencies(
            advanceWorkOrder: AdvanceWorkOrder(orders),
            uploadWorkOrderMedia: UploadWorkOrderMedia(orders),
            loadWorkOrderHistory: LoadWorkOrderHistory(orders),
          ),
          loadParts: LoadParts(_FakePartsRepository()),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('phone uses bottom navigation and opens parts', (tester) async {
    await tester.pumpWidget(_app(tester, const Size(390, 844)));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await tester.tap(find.text('零件').last);
    await tester.pumpAndSettle();

    expect(find.text('零件库存'), findsWidgets);
    expect(find.text('K404-00007A'), findsOneWidget);
  });

  testWidgets('tablet uses a navigation rail', (tester) async {
    await tester.pumpWidget(_app(tester, const Size(1024, 768)));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
