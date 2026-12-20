import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';

sealed class ShellEvent {
  factory ShellEvent.started() = ShellStartedEvent;
  factory ShellEvent.routeChanged(WorkspaceTabEnum tab) = ShellRouteChangedEvent;
  factory ShellEvent.navItemPressed(WorkspaceTabEnum tab) = ShellNavItemPressedEvent;
  factory ShellEvent.brandPressed({required Duration duration}) = ShellBrandPressedEvent;
  factory ShellEvent.exportPressed() = ShellExportPressedEvent;
  factory ShellEvent.savePressed() = ShellSavePressedEvent;
  factory ShellEvent.appDesignPressed() = ShellAppDesignPressedEvent;
  factory ShellEvent.signInPressed() = ShellSignInPressedEvent;
}

class ShellStartedEvent implements ShellEvent {
  ShellStartedEvent();
}

/// The router shows [tab] (first screen, browser back / forward, typed address).
class ShellRouteChangedEvent implements ShellEvent {
  final WorkspaceTabEnum tab;

  ShellRouteChangedEvent(this.tab);
}

class ShellNavItemPressedEvent implements ShellEvent {
  final WorkspaceTabEnum tab;

  ShellNavItemPressedEvent(this.tab);
}

/// The brand link (`href="#"`): back to the top of the page, in [duration] (zero with reduced motion).
class ShellBrandPressedEvent implements ShellEvent {
  final Duration duration;

  ShellBrandPressedEvent({required this.duration});
}

class ShellExportPressedEvent implements ShellEvent {
  ShellExportPressedEvent();
}

class ShellSavePressedEvent implements ShellEvent {
  ShellSavePressedEvent();
}

class ShellAppDesignPressedEvent implements ShellEvent {
  ShellAppDesignPressedEvent();
}

class ShellSignInPressedEvent implements ShellEvent {
  ShellSignInPressedEvent();
}
