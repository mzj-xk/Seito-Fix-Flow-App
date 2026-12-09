import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/app/auth_gate.dart';
import 'package:seito_fix_flow/app/di.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_cubit.dart';
import 'package:seito_fix_flow/shared/theme/app_theme.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_locale_storage.dart';
import '../support/fake_theme_mode_storage.dart';
import '../support/in_memory_session_store.dart';
import '../support/test_dependencies.dart';

Widget _app(AppDependencies dependencies) {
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
        home: AuthGate(dependencies: dependencies),
      ),
    ),
  );
}

void main() {
  testWidgets('restores a saved session straight into the work order list', (tester) async {
    await tester.pumpWidget(
      _app(testDependencies(session: InMemorySessionStore(token: 'token-abc'))),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Mike Mai'), findsWidgets);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('returns to login when a feature reports session expiry', (tester) async {
    final dependencies = testDependencies(
      session: InMemorySessionStore(token: 'token-abc'),
    );
    await tester.pumpWidget(_app(dependencies));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNothing);

    dependencies.sessionExpiry.notify();
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('shows the login form when there is no saved session', (tester) async {
    await tester.pumpWidget(_app(testDependencies()));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('returns to login when the saved token is rejected', (tester) async {
    await tester.pumpWidget(
      _app(
        testDependencies(
          authRepository: const FailingMeAuthRepository(FailureCode.unauthenticated),
          session: InMemorySessionStore(token: 'expired'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
