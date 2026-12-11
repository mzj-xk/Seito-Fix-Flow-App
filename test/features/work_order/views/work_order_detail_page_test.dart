import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../support/fake_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/upload_work_order_media.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/work_order_detail_dependencies.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_detail_page.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';
import 'package:seito_fix_flow/shared/theme/app_theme.dart';

import '../../../support/fake_locale_storage.dart';

Widget _app({
  required WorkOrder order,
  required WorkOrderRepository repository,
}) {
  final dependencies = WorkOrderDetailDependencies(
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
        home: WorkOrderDetailPage(
          order: order,
          dependencies: dependencies,
          operator: const User(
            id: 'u-1',
            name: 'Engineer',
            role: UserRole.engineer,
            employeeCode: '0088001',
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the primary action and advances the status',
      (tester) async {
    final repository = FakeWorkOrderRepository(delay: Duration.zero);
    final order = await repository.findById('1');

    await tester.pumpWidget(_app(order: order, repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Accept'), findsOneWidget);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('Depart'), findsOneWidget);
  });

  testWidgets('shows no action for a completed order', (tester) async {
    final repository = FakeWorkOrderRepository(delay: Duration.zero);
    final order = await repository.findById('8');

    await tester.pumpWidget(_app(order: order, repository: repository));
    await tester.pumpAndSettle();

    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('copies the job number and shows a confirmation',
      (tester) async {
    final repository = FakeWorkOrderRepository(delay: Duration.zero);
    final order = await repository.findById('1');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(_app(order: order, repository: repository));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.phone_outlined), findsOneWidget);
    expect(find.byIcon(Icons.copy), findsNWidgets(3));

    await tester.tap(find.byIcon(Icons.copy).first);
    await tester.pumpAndSettle();

    expect(find.text('Copied'), findsOneWidget);
  });
}
