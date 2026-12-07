import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/l10n/locale_cubit.dart';

const _supportedLocales = <Locale>[
  Locale('en'),
  Locale('zh', 'TW'),
  Locale('zh', 'CN'),
];

String _label(BuildContext context, Locale locale) =>
    switch (locale.languageCode) {
      'en' => context.l10n.languageEnglish,
      'zh' => locale.countryCode == 'CN'
          ? context.l10n.languageSimplifiedChinese
          : context.l10n.languageTraditionalChinese,
      _ => locale.languageCode,
    };

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({
    super.key,
    this.color,
    this.showLabel = false,
  });

  final Color? color;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context);
    final icon = Icon(Icons.language, color: color);

    return PopupMenuButton<Locale>(
      tooltip: context.l10n.commonLanguage,
      icon: showLabel ? null : icon,
      initialValue: current,
      onSelected: (locale) => context.read<LocaleCubit>().setLocale(locale),
      itemBuilder: (context) => [
        for (final locale in _supportedLocales)
          PopupMenuItem<Locale>(
            value: locale,
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  child: locale == current
                      ? const Icon(Icons.check, size: 18)
                      : null,
                ),
                const SizedBox(width: 8),
                Text(_label(context, locale)),
              ],
            ),
          ),
      ],
      child: showLabel
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(width: 6),
                  Text(
                    _label(context, current),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
