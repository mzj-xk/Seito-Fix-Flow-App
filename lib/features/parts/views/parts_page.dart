import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:seito_fix_flow/features/parts/bloc/parts_bloc.dart';
import 'package:seito_fix_flow/features/parts/bloc/parts_event.dart';
import 'package:seito_fix_flow/features/parts/domain/entities/part.dart';
import 'package:seito_fix_flow/features/parts/domain/usecases/load_parts.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/l10n/failure_l10n.dart';
import 'package:seito_fix_flow/shared/utils/debouncer.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';
import 'package:seito_fix_flow/shared/widgets/language_switcher.dart';
import 'package:seito_fix_flow/shared/widgets/theme_switcher.dart';

class PartsPage extends StatelessWidget {
  const PartsPage({super.key, required this.loadParts});

  final LoadParts loadParts;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PartsBloc(loadParts: loadParts)..add(const PartsStarted()),
      child: const _PartsView(),
    );
  }
}

class _PartsView extends StatefulWidget {
  const _PartsView();

  @override
  State<_PartsView> createState() => _PartsViewState();
}

class _PartsViewState extends State<_PartsView> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(
    duration: const Duration(milliseconds: 300),
  );

  @override
  void dispose() {
    _searchDebouncer.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.partsTitle),
        actions: const [
          ThemeSwitcher(),
          LanguageSwitcher(),
          SizedBox(width: Insets.sm),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              Insets.sm,
              Insets.lg,
              0,
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: context.l10n.partsSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.partsClear,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          context.read<PartsBloc>().add(
                            const PartsKeywordChanged(''),
                          );
                          setState(() {});
                        },
                      ),
              ),
              onChanged: (value) {
                context.read<PartsBloc>().add(PartsKeywordChanged(value));
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<PartsBloc, PartsState>(
              builder: (context, state) {
                return switch (state) {
                  PartsInitial() || PartsInProgress() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  PartsFailure(:final failure) => _PartsError(
                    message: context.messageFor(failure.code),
                    onRetry: () =>
                        context.read<PartsBloc>().add(const PartsRefreshed()),
                  ),
                  PartsSuccess(:final parts) =>
                    parts.isEmpty
                        ? Center(child: Text(context.l10n.partsEmpty))
                        : ListView.separated(
                            padding: const EdgeInsets.all(Insets.lg),
                            itemCount: parts.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: Insets.md),
                            itemBuilder: (context, index) => _PartCard(
                              part: parts[index],
                              languageTag: Localizations.localeOf(
                                context,
                              ).toLanguageTag(),
                            ),
                          ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PartCard extends StatelessWidget {
  const _PartCard({required this.part, required this.languageTag});

  final Part part;
  final String languageTag;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hkd = NumberFormat.currency(
      symbol: 'HK\$',
      decimalDigits: 2,
    ).format(part.priceHkd);
    final cny = NumberFormat.currency(
      symbol: '¥',
      decimalDigits: 2,
    ).format(part.priceCny);
    final stockColor = part.stockQuantity <= 0
        ? colors.danger
        : part.stockQuantity < 5
        ? colors.warning
        : colors.success;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    part.nameFor(languageTag),
                    style: textTheme.titleMedium,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      hkd,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      cny,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Insets.xs),
            Text(
              part.partNo,
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: Insets.sm),
            Row(
              children: [
                if (part.category != null)
                  Text(
                    _categoryLabel(context, part.category),
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                const Spacer(),
                Text(
                  '${context.l10n.partsStock} ${part.stockQuantity} ${_unitLabel(context, part.unit)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: stockColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _categoryLabel(BuildContext context, String? category) =>
    switch (category) {
      'printer' => context.l10n.partCategoryPrinter,
      'consumable' => context.l10n.partCategoryConsumable,
      'accessory' => context.l10n.partCategoryAccessory,
      'payment' => context.l10n.partCategoryPayment,
      'power' => context.l10n.partCategoryPower,
      'cable' => context.l10n.partCategoryCable,
      _ => category ?? '—',
    };

String _unitLabel(BuildContext context, String unit) => switch (unit) {
  'pcs' => context.l10n.partUnitPcs,
  'roll' => context.l10n.partUnitRoll,
  'piece' => context.l10n.partUnitPiece,
  'set' => context.l10n.partUnitSet,
  'box' => context.l10n.partUnitBox,
  'm' => context.l10n.partUnitMeter,
  _ => unit,
};

class _PartsError extends StatelessWidget {
  const _PartsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: Insets.sm),
          FilledButton(
            onPressed: onRetry,
            child: Text(context.l10n.commonRetry),
          ),
        ],
      ),
    );
  }
}
