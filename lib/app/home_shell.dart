import 'package:flutter/material.dart';
import 'package:seito_fix_flow/features/parts/domain/usecases/load_parts.dart';
import 'package:seito_fix_flow/features/parts/views/parts_page.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/watch_work_orders.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/work_order_detail_dependencies.dart';
import 'package:seito_fix_flow/features/work_order/views/work_order_list_page.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/theme/app_tokens.dart';

/// Top-level navigation for the authenticated app.
///
/// Phone: bottom NavigationBar. Tablet: NavigationRail when the remaining
/// content width can still support the work-order master-detail layout.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.user,
    required this.loadWorkOrders,
    required this.watchWorkOrders,
    required this.detailDependencies,
    required this.onLogout,
    this.loadParts,
  });

  final User user;
  final LoadWorkOrders loadWorkOrders;
  final WatchWorkOrders? watchWorkOrders;
  final WorkOrderDetailDependencies detailDependencies;
  final VoidCallback onLogout;
  final LoadParts? loadParts;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final loadParts = widget.loadParts;
    if (loadParts == null) {
      return WorkOrderListPage(
        user: widget.user,
        onLogout: widget.onLogout,
        loadWorkOrders: widget.loadWorkOrders,
        watchWorkOrders: widget.watchWorkOrders,
        detailDependencies: widget.detailDependencies,
      );
    }

    final pages = [
      WorkOrderListPage(
        user: widget.user,
        onLogout: widget.onLogout,
        loadWorkOrders: widget.loadWorkOrders,
        watchWorkOrders: widget.watchWorkOrders,
        detailDependencies: widget.detailDependencies,
      ),
      PartsPage(loadParts: loadParts),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail =
            constraints.maxWidth >= Breakpoints.expanded + 80 &&
            constraints.maxHeight >= Breakpoints.compact;

        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (next) =>
                      setState(() => _index = next),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.assignment_outlined),
                      selectedIcon: const Icon(Icons.assignment),
                      label: Text(context.l10n.homeTabWorkOrders),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.inventory_2_outlined),
                      selectedIcon: const Icon(Icons.inventory_2),
                      label: Text(context.l10n.homeTabParts),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(index: _index, children: pages),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (next) => setState(() => _index = next),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.assignment_outlined),
                selectedIcon: const Icon(Icons.assignment),
                label: context.l10n.homeTabWorkOrders,
              ),
              NavigationDestination(
                icon: const Icon(Icons.inventory_2_outlined),
                selectedIcon: const Icon(Icons.inventory_2),
                label: context.l10n.homeTabParts,
              ),
            ],
          ),
        );
      },
    );
  }
}
