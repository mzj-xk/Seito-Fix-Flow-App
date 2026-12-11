import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/work_order_list_policy.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/work_order_detail_dependencies.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_detail_page.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_card.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_filter_bar.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/l10n/failure_l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';
import 'package:seito_fix_flow/shared/widgets/language_switcher.dart';
import 'package:seito_fix_flow/shared/widgets/theme_switcher.dart';

enum _AppMenuAction { parts, logout }

class WorkOrderListPage extends StatelessWidget {
  const WorkOrderListPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.loadWorkOrders,
    required this.detailDependencies,
    this.onOpenParts,
    this.watchWorkOrders,
  });

  final User user;
  final VoidCallback onLogout;
  final LoadWorkOrders loadWorkOrders;
  final WatchWorkOrders? watchWorkOrders;
  final WorkOrderDetailDependencies detailDependencies;
  final VoidCallback? onOpenParts;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkOrderListBloc(
        loadWorkOrders: loadWorkOrders,
        watchWorkOrders: watchWorkOrders,
        currentUserId: user.id,
      )..add(const WorkOrderListStarted()),
      child: _WorkOrderListBody(
        user: user,
        onLogout: onLogout,
        detailDependencies: detailDependencies,
        onOpenParts: onOpenParts,
      ),
    );
  }
}

class _WorkOrderListBody extends StatefulWidget {
  const _WorkOrderListBody({
    required this.user,
    required this.onLogout,
    required this.detailDependencies,
    this.onOpenParts,
  });

  final User user;
  final VoidCallback onLogout;
  final WorkOrderDetailDependencies detailDependencies;
  final VoidCallback? onOpenParts;

  @override
  State<_WorkOrderListBody> createState() => _WorkOrderListBodyState();
}

class _WorkOrderListBodyState extends State<_WorkOrderListBody> {
  String? _selectedOrderId;

  void _showNotice(WorkOrderListNotice notice) {
    if (!mounted) return;
    if (notice.type == WorkOrderListNoticeType.created) {
      _showSnackBar(Text(context.l10n.workOrderNewArrived(notice.order.jobNo)));
      return;
    }
    _showSnackBar(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.workOrderNewArrived(notice.order.jobNo),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.workOrderAssignedBody(
              notice.order.assigneeEmployeeCode ??
                  widget.user.employeeCode ??
                  '',
              notice.order.assigneeName ?? widget.user.name,
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(Widget content) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: content));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WorkOrderListBloc, WorkOrderListState>(
      listenWhen: (previous, current) {
        final previousNotice = previous is WorkOrderListSuccess
            ? previous.notice?.id
            : null;
        final currentNotice = current is WorkOrderListSuccess
            ? current.notice?.id
            : null;
        return currentNotice != null && currentNotice != previousNotice;
      },
      listener: (context, state) {
        final loaded = state as WorkOrderListSuccess;
        final notice = loaded.notice;
        if (notice != null) _showNotice(notice);
      },
      child: _buildScaffold(context),
    );
  }

  Future<void> _openOrder(WorkOrder order, bool expanded) async {
    if (expanded) {
      setState(() => _selectedOrderId = order.id);
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => WorkOrderDetailPage(
          order: order,
          dependencies: widget.detailDependencies,
          operator: widget.user,
        ),
      ),
    );
    if (!mounted) return;
    context.read<WorkOrderListBloc>().add(const WorkOrderListRefreshed());
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.workOrderTitle,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          const ThemeSwitcher(),
          const LanguageSwitcher(),
          PopupMenuButton<_AppMenuAction>(
            icon: const Icon(Icons.more_vert),
            onSelected: (action) {
              if (action == _AppMenuAction.logout) {
                widget.onLogout();
              } else if (action == _AppMenuAction.parts) {
                widget.onOpenParts?.call();
              }
            },
            itemBuilder: (context) => [
              if (widget.onOpenParts != null)
                PopupMenuItem(
                  value: _AppMenuAction.parts,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: ControlSize.icon,
                      ),
                      const SizedBox(width: Insets.sm),
                      Text(context.l10n.partsTitle),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: _AppMenuAction.logout,
                child: Row(
                  children: [
                    const Icon(Icons.logout, size: ControlSize.icon),
                    const SizedBox(width: Insets.sm),
                    Text(context.l10n.homeLogout),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: Insets.sm),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              Insets.sm,
              Insets.lg,
              0,
            ),
            child: Text(
              context.l10n.homeWelcome(widget.user.name),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: BlocBuilder<WorkOrderListBloc, WorkOrderListState>(
              builder: (context, state) => LayoutBuilder(
                builder: (context, constraints) {
                  final expanded = constraints.maxWidth >= Breakpoints.expanded;
                  return switch (state) {
                    WorkOrderListInitial() || WorkOrderListInProgress() =>
                      const Center(child: CircularProgressIndicator()),
                    WorkOrderListFailure(:final failure) => _ErrorView(
                      failure: failure,
                      onRetry: () => context.read<WorkOrderListBloc>().add(
                        const WorkOrderListStarted(),
                      ),
                    ),
                    WorkOrderListSuccess() =>
                      expanded
                          ? _ExpandedBody(
                              state: state,
                              selectedOrderId: _selectedOrderId,
                              user: widget.user,
                              detailDependencies: widget.detailDependencies,
                              onSelect: (id) =>
                                  setState(() => _selectedOrderId = id),
                            )
                          : _LoadedView(
                              state: state,
                              onOpenOrder: (order) => _openOrder(order, false),
                            ),
                  };
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({
    required this.state,
    required this.selectedOrderId,
    required this.user,
    required this.detailDependencies,
    required this.onSelect,
  });

  final WorkOrderListSuccess state;
  final String? selectedOrderId;
  final User user;
  final WorkOrderDetailDependencies detailDependencies;
  final ValueChanged<String> onSelect;

  WorkOrder? get selected {
    for (final order in filterWorkOrders(
      state.orders,
      state.filter,
      state.keyword,
    )) {
      if (order.id == selectedOrderId) return order;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final order = selected;
    return LayoutBuilder(
      builder: (context, constraints) {
        final listWidth = constraints.maxWidth >= Breakpoints.large
            ? 420.0
            : 360.0;
        return Row(
          children: [
            SizedBox(
              width: listWidth,
              child: _LoadedView(
                state: state,
                onOpenOrder: (next) => onSelect(next.id),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: order == null
                  ? const _NoSelectionView()
                  : WorkOrderDetailHost(
                      key: ValueKey(order),
                      order: order,
                      operator: user,
                      dependencies: detailDependencies,
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _NoSelectionView extends StatelessWidget {
  const _NoSelectionView();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Text(
          context.l10n.workOrderSelectPrompt,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
      ),
    );
  }
}

class _LoadedView extends StatefulWidget {
  const _LoadedView({required this.state, required this.onOpenOrder});

  final WorkOrderListSuccess state;
  final ValueChanged<WorkOrder> onOpenOrder;

  @override
  State<_LoadedView> createState() => _LoadedViewState();
}

class _LoadedViewState extends State<_LoadedView> {
  /// Guards pull-to-refresh + post-detail refresh against double taps.
  final TextEditingController _searchController = TextEditingController();

  WorkOrderListSuccess get state => widget.state;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<WorkOrderListBloc>();
    final done = bloc.stream.firstWhere(
      (next) =>
          (next is WorkOrderListSuccess && !next.isRefreshing) ||
          next is WorkOrderListFailure,
    );
    bloc.add(const WorkOrderListRefreshed());
    await done;
  }

  @override
  Widget build(BuildContext context) {
    final orders = filterWorkOrders(state.orders, state.filter, state.keyword);
    final searching = state.keyword.trim().isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.lg,
            Insets.sm,
            Insets.lg,
            0,
          ),
          child: RepaintBoundary(
            child: TextField(
              key: const Key('workOrderSearchField'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: context.l10n.workOrderSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: state.keyword.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.workOrderSearchClear,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          context.read<WorkOrderListBloc>().add(
                            const WorkOrderListKeywordChanged(''),
                          );
                        },
                      ),
              ),
              onChanged: (value) => context.read<WorkOrderListBloc>().add(
                WorkOrderListKeywordChanged(value),
              ),
            ),
          ),
        ),
        WorkOrderFilterBar(
          selected: state.filter,
          onChanged: (filter) => context.read<WorkOrderListBloc>().add(
            WorkOrderListFilterChanged(filter),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: orders.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(Insets.xl),
                    children: [
                      const SizedBox(height: 120),
                      _EmptyView(
                        message: searching
                            ? context.l10n.workOrderSearchEmpty
                            : null,
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      Insets.lg,
                      Insets.sm,
                      Insets.lg,
                      Insets.xl,
                    ),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: Insets.md),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return WorkOrderCard(
                        order: order,
                        onTap: () => widget.onOpenOrder(order),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Icon(
          message == null ? Icons.inbox_outlined : Icons.search_off,
          size: 48,
          color: colors.textPlaceholder,
        ),
        const SizedBox(height: Insets.md),
        Text(
          message ?? context.l10n.workOrderEmptyTitle,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium,
        ),
        if (message == null) ...[
          const SizedBox(height: Insets.xs),
          Text(
            context.l10n.workOrderEmptySubtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: colors.danger),
            const SizedBox(height: Insets.md),
            Text(
              context.l10n.workOrderErrorTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: Insets.xs),
            Text(
              context.messageFor(failure.code),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: Insets.lg),
            SizedBox(
              width: 160,
              child: FilledButton(
                onPressed: onRetry,
                child: Text(context.l10n.workOrderRetry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
