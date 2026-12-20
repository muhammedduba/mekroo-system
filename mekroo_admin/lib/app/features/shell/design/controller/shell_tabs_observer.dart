import 'package:auto_route/auto_route.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';

/// Tells the shell which screen the tabs router shows. The tabs follow the [WorkspaceTabEnum] order.
class ShellTabsObserver extends AutoRouterObserver {
  ShellTabsObserver({required this.onTabChanged});

  final void Function(WorkspaceTabEnum tab) onTabChanged;

  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) =>
      onTabChanged(WorkspaceTabEnum.values[route.index]);

  @override
  void didChangeTabRoute(TabPageRoute route, TabPageRoute previousRoute) =>
      onTabChanged(WorkspaceTabEnum.values[route.index]);
}
