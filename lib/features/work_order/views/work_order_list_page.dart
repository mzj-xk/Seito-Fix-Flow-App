import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_state.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_detail_page.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_card.dart';
import 'package:seito_fix_flow/features/work_order/widgets/work_order_filter_bar.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/l10n/failure_l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';
import 'package:seito_fix_flow/shared/utils/throttler.dart';
import 'package:seito_fix_flow/shared/widgets/language_switcher.dart';

class WorkOrderListPage extends StatelessWidget {
  const WorkOrderListPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.repository,
    this.loadWorkOrders,
    this.watchWorkOrders,
  });

  final User user;
  final VoidCallback onLogout;
  final WorkOrderRepository repository;
  final LoadWorkOrders? loadWorkOrders;
  final WatchWorkOrders? watchWorkOrders;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkOrderListBloc(
        loadWorkOrders: loadWorkOrders ?? LoadWorkOrders(repository),
        watchWorkOrders: watchWorkOrders,
      )..add(const WorkOrderListStarted()),
      child: _WorkOrderListBody(
        user: user,
        onLogout: onLogout,
        repository: repository,
      ),
    );
  }
}

class _WorkOrderListBody extends StatefulWidget {
  const _WorkOrderListBody({
    required this.user,
    required this.onLogout,
    required this.repository,
  });

  final User user;
  final VoidCallback onLogout;
  final WorkOrderRepository repository;

  @override
  State<_WorkOrderListBody> createState() => _WorkOrderListBodyState();
}

class _WorkOrderListBodyState extends State<_WorkOrderListBody> {
  StreamSubscription<WorkOrder>? _createdSubscription;

  @override
  void initState() {
    super.initState();
    // Web 建单 → 服务端广播 → 这里弹一条提示（列表已由 Bloc 插入）。
    _createdSubscription =
        context.read<WorkOrderListBloc>().createdOrders.listen(_onCreatedOrder);
  }

  void _onCreatedOrder(WorkOrder order) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.workOrderNewArrived(order.jobNo))),
      );
  }

  @override
  void dispose() {
    _createdSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WorkOrderListBloc, WorkOrderListState>(
      // Expired / invalid token: drop the session instead of showing a retry.
      listenWhen: (previous, current) =>
          current is WorkOrderListFailure && previous != current,
      listener: (context, state) {
        if (state is WorkOrderListFailure &&
            state.failure.code == FailureCode.unauthenticated) {
          widget.onLogout();
        }
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.workOrderTitle),
        actions: [
          const LanguageSwitcher(),
          TextButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout, size: ControlSize.icon),
            label: Text(context.l10n.homeLogout),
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
              builder: (context, state) => switch (state) {
                WorkOrderListInitial() || WorkOrderListLoading() =>
                  const Center(child: CircularProgressIndicator()),
                WorkOrderListFailure(:final failure) => _ErrorView(
                    failure: failure,
                    onRetry: () => context
                        .read<WorkOrderListBloc>()
                        .add(const WorkOrderListStarted()),
                  ),
                WorkOrderListLoaded() => _LoadedView(
                    state: state,
                    repository: widget.repository,
                    user: widget.user,
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadedView extends StatefulWidget {
  const _LoadedView({
    required this.state,
    required this.repository,
    required this.user,
  });

  final WorkOrderListLoaded state;
  final WorkOrderRepository repository;
  final User user;

  @override
  State<_LoadedView> createState() => _LoadedViewState();
}

class _LoadedViewState extends State<_LoadedView> {
  /// Guards pull-to-refresh + post-detail refresh against double taps.
  final Throttler _refreshThrottle = Throttler(
    interval: const Duration(milliseconds: 500),
  );

  WorkOrderListLoaded get state => widget.state;

  WorkOrderRepository get repository => widget.repository;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<WorkOrderListBloc>();
    final done = bloc.stream.firstWhere(
      (next) =>
          (next is WorkOrderListLoaded && !next.isRefreshing) ||
          next is WorkOrderListFailure,
    );
    bloc.add(const WorkOrderListRefreshed());
    await done;
  }

  @override
  Widget build(BuildContext context) {
    final orders = state.visibleOrders;

    return Column(
      children: [
        WorkOrderFilterBar(
          selected: state.filter,
          onChanged: (filter) => context
              .read<WorkOrderListBloc>()
              .add(WorkOrderListFilterChanged(filter)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: orders.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(Insets.xl),
                    children: const [
                      SizedBox(height: 120),
                      _EmptyView(),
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
                        onTap: () async {
                          await Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => WorkOrderDetailPage(
                                order: order,
                                repository: repository,
                                operator: widget.user,                              ),
                            ),
                          );
                          if (!context.mounted) return;
                          _refreshThrottle.run(() {
                            context
                                .read<WorkOrderListBloc>()
                                .add(const WorkOrderListRefreshed());
                          });
                        },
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
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Icon(Icons.inbox_outlined, size: 48, color: colors.textPlaceholder),
        const SizedBox(height: Insets.md),
        Text(context.l10n.workOrderEmptyTitle, style: textTheme.titleMedium),
        const SizedBox(height: Insets.xs),
        Text(
          context.l10n.workOrderEmptySubtitle,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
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
              style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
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
