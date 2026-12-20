// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i7;
import 'package:mekroo_admin/app/features/cities/design/page/cities_page.dart'
    as _i1;
import 'package:mekroo_admin/app/features/dashboard/design/page/dashboard_page.dart'
    as _i2;
import 'package:mekroo_admin/app/features/routes/edit/design/page/route_edit_page.dart'
    as _i3;
import 'package:mekroo_admin/app/features/routes/list/design/page/routes_page.dart'
    as _i4;
import 'package:mekroo_admin/app/features/settings/design/page/settings_page.dart'
    as _i5;
import 'package:mekroo_admin/app/features/shell/design/page/shell_page.dart'
    as _i6;

/// generated route for
/// [_i1.CitiesPage]
class CitiesRoute extends _i7.PageRouteInfo<void> {
  const CitiesRoute({List<_i7.PageRouteInfo>? children})
    : super(CitiesRoute.name, initialChildren: children);

  static const String name = 'CitiesRoute';

  static _i7.PageInfo page = _i7.PageInfo(
    name,
    builder: (data) {
      return _i7.WrappedRoute(child: const _i1.CitiesPage());
    },
  );
}

/// generated route for
/// [_i2.DashboardPage]
class DashboardRoute extends _i7.PageRouteInfo<void> {
  const DashboardRoute({List<_i7.PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static _i7.PageInfo page = _i7.PageInfo(
    name,
    builder: (data) {
      return _i7.WrappedRoute(child: const _i2.DashboardPage());
    },
  );
}

/// generated route for
/// [_i3.RouteEditPage]
class RouteEditRoute extends _i7.PageRouteInfo<void> {
  const RouteEditRoute({List<_i7.PageRouteInfo>? children})
    : super(RouteEditRoute.name, initialChildren: children);

  static const String name = 'RouteEditRoute';

  static _i7.PageInfo page = _i7.PageInfo(
    name,
    builder: (data) {
      return _i7.WrappedRoute(child: const _i3.RouteEditPage());
    },
  );
}

/// generated route for
/// [_i4.RoutesPage]
class RoutesRoute extends _i7.PageRouteInfo<void> {
  const RoutesRoute({List<_i7.PageRouteInfo>? children})
    : super(RoutesRoute.name, initialChildren: children);

  static const String name = 'RoutesRoute';

  static _i7.PageInfo page = _i7.PageInfo(
    name,
    builder: (data) {
      return _i7.WrappedRoute(child: const _i4.RoutesPage());
    },
  );
}

/// generated route for
/// [_i5.SettingsPage]
class SettingsRoute extends _i7.PageRouteInfo<void> {
  const SettingsRoute({List<_i7.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i7.PageInfo page = _i7.PageInfo(
    name,
    builder: (data) {
      return _i7.WrappedRoute(child: const _i5.SettingsPage());
    },
  );
}

/// generated route for
/// [_i6.ShellPage]
class ShellRoute extends _i7.PageRouteInfo<void> {
  const ShellRoute({List<_i7.PageRouteInfo>? children})
    : super(ShellRoute.name, initialChildren: children);

  static const String name = 'ShellRoute';

  static _i7.PageInfo page = _i7.PageInfo(
    name,
    builder: (data) {
      return _i7.WrappedRoute(child: const _i6.ShellPage());
    },
  );
}
