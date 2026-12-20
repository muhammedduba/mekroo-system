sealed class DashboardEvent {
  factory DashboardEvent.started() = DashboardStartedEvent;
  factory DashboardEvent.routesPressed() = DashboardRoutesPressedEvent;
}

class DashboardStartedEvent implements DashboardEvent {
  DashboardStartedEvent();
}

/// "استعراض المسارات" (`onRoutes={() => T('routes')}`).
class DashboardRoutesPressedEvent implements DashboardEvent {
  DashboardRoutesPressedEvent();
}
