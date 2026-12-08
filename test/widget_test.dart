import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/app/app.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';

import 'support/fake_locale_storage.dart';
import 'support/test_dependencies.dart';

void main() {
  testWidgets('shows the login form on launch', (tester) async {
    await tester.pumpWidget(
      App(
        dependencies: testDependencies(),
        localeCubit: LocaleCubit(FakeLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
