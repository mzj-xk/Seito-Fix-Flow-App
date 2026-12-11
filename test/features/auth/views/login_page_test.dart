import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/app/auth_gate.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_list_page.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_cubit.dart';
import 'package:seito_fix_flow/shared/theme/app_theme.dart';
import 'package:seito_fix_flow/shared/widgets/language_switcher.dart';

import '../../../support/fake_locale_storage.dart';
import '../../../support/fake_theme_mode_storage.dart';
import '../../../support/test_dependencies.dart';

Widget _app() {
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
        locale: locale ?? const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AuthGate(dependencies: testDependencies()),
      ),
    ),
  );
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), '0088001');
  await tester.enterText(find.byType(TextFormField).at(1), '123456');
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows validation messages when the form is empty', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.enterText(find.byType(TextFormField).at(1), '');

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Please enter your account'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('navigates to the home page with valid credentials', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await _signIn(tester);

    expect(find.byType(WorkOrderListPage), findsOneWidget);
    expect(find.text('Welcome, Mike Mai'), findsOneWidget);
  });

  testWidgets('shows an error message with invalid credentials', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    await tester.enterText(find.byType(TextFormField).at(0), '0088001');
    await tester.enterText(find.byType(TextFormField).at(1), '000000');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect account or password'), findsOneWidget);
  });

  testWidgets('shows the forgot password dialog', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot password'), findsOneWidget);
    expect(
      find.text(
        'Please contact your dispatcher or administrator to reset your password.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('signs out and returns to the login page', (tester) async {
    await tester.pumpWidget(_app());
    await _signIn(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('toggles the theme from the icon next to the language switcher', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  testWidgets('switches the login page language', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.byType(LanguageSwitcher));
    await tester.pumpAndSettle();
    await tester.tap(find.text('繁體中文'));
    await tester.pumpAndSettle();

    expect(find.text('維修部工程師登入'), findsOneWidget);
  });

  testWidgets('switches the home page language', (tester) async {
    await tester.pumpWidget(_app());
    await _signIn(tester);

    await tester.tap(find.byType(LanguageSwitcher));
    await tester.pumpAndSettle();
    await tester.tap(find.text('简体中文'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('退出登录'), findsOneWidget);
  });

  testWidgets(
    'keeps the language switcher above the form when the keyboard opens',
    (tester) async {
      await tester.pumpWidget(_app());

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();

      final switcher = tester.getRect(find.byType(LanguageSwitcher));
      final card = tester.getRect(find.byType(Card));

      expect(switcher.overlaps(card), isFalse);
    },
  );
}
