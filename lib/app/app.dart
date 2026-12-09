import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:seito_fix_flow/app/auth_gate.dart';
import 'package:seito_fix_flow/app/di.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';
import 'package:seito_fix_flow/shared/l10n/locale_storage.dart';
import 'package:seito_fix_flow/shared/theme/app_theme.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_cubit.dart';
import 'package:seito_fix_flow/shared/theme/theme_mode_storage.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.dependencies,
    this.localeCubit,
    this.themeCubit,
  });

  final AppDependencies dependencies;
  final LocaleCubit? localeCubit;
  final ThemeModeCubit? themeCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>(
          create: (_) =>
              localeCubit ?? LocaleCubit(SharedPreferencesLocaleStorage()),
        ),
        BlocProvider<ThemeModeCubit>(
          create: (_) =>
              themeCubit ?? ThemeModeCubit(SharedPreferencesThemeModeStorage()),
        ),
      ],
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
    final themeMode = context.watch<ThemeModeCubit>().state;

    return MaterialApp(
      title: 'Seito Fix Flow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      // Theme colours switch in one frame; interpolating fill colours made the
      // search field look like it flashed during a toggle.
      themeAnimationDuration: Duration.zero,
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
