import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:seito_fix_flow/app/auth_gate.dart';
import 'package:seito_fix_flow/app/di.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';
import 'package:seito_fix_flow/shared/l10n/locale_storage.dart';
import 'package:seito_fix_flow/shared/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.dependencies,
    this.localeCubit,
  });

  final AppDependencies dependencies;
  final LocaleCubit? localeCubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LocaleCubit>(
      create: (_) =>
          localeCubit ?? LocaleCubit(SharedPreferencesLocaleStorage()),
      child: _AppView(dependencies: dependencies),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView({required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;

    return MaterialApp(
      title: 'Seito Fix Flow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: AuthGate(dependencies: dependencies),
    );
  }
}
