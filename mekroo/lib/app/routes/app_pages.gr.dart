// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i8;
import 'package:flutter/material.dart' as _i9;
import 'package:mekroo/app/configs/enums/direction_field_enum.dart' as _i12;
import 'package:mekroo/app/configs/enums/search_mode_enum.dart' as _i10;
import 'package:mekroo/app/features/home/data/models/place_model.dart' as _i11;
import 'package:mekroo/app/features/home/map/design/page/home_map_page.dart'
    as _i1;
import 'package:mekroo/app/features/home/search/design/page/home_search_page.dart'
    as _i2;
import 'package:mekroo/app/features/info/details/design/page/info_details_page.dart'
    as _i3;
import 'package:mekroo/app/features/info/suggestion/design/page/info_suggestion_page.dart'
    as _i4;
import 'package:mekroo/app/features/onboarding/design/page/onboarding_page.dart'
    as _i5;
import 'package:mekroo/app/features/splash/design/page/splash_page.dart' as _i6;
import 'package:mekroo/app/features/welcome/design/page/welcome_page.dart'
    as _i7;

/// generated route for
/// [_i1.HomeMapPage]
class HomeMapRoute extends _i8.PageRouteInfo<void> {
  const HomeMapRoute({List<_i8.PageRouteInfo>? children})
    : super(HomeMapRoute.name, initialChildren: children);

  static const String name = 'HomeMapRoute';

  static _i8.PageInfo page = _i8.PageInfo(
    name,
    builder: (data) {
      return _i8.WrappedRoute(child: const _i1.HomeMapPage());
    },
  );
}

/// generated route for
/// [_i2.HomeSearchPage]
class HomeSearchRoute extends _i8.PageRouteInfo<HomeSearchRouteArgs> {
  HomeSearchRoute({
    _i9.Key? key,
    required _i10.SearchModeEnum mode,
    String? query,
    _i11.PlaceModel? origin,
    _i11.PlaceModel? destination,
    _i12.DirectionFieldEnum? focusField,
    List<_i8.PageRouteInfo>? children,
  }) : super(
         HomeSearchRoute.name,
         args: HomeSearchRouteArgs(
           key: key,
           mode: mode,
           query: query,
           origin: origin,
           destination: destination,
           focusField: focusField,
         ),
         initialChildren: children,
       );

  static const String name = 'HomeSearchRoute';

  static _i8.PageInfo page = _i8.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<HomeSearchRouteArgs>();
      return _i8.WrappedRoute(
        child: _i2.HomeSearchPage(
          key: args.key,
          mode: args.mode,
          query: args.query,
          origin: args.origin,
          destination: args.destination,
          focusField: args.focusField,
        ),
      );
    },
  );
}

class HomeSearchRouteArgs {
  const HomeSearchRouteArgs({
    this.key,
    required this.mode,
    this.query,
    this.origin,
    this.destination,
    this.focusField,
  });

  final _i9.Key? key;

  final _i10.SearchModeEnum mode;

  final String? query;

  final _i11.PlaceModel? origin;

  final _i11.PlaceModel? destination;

  final _i12.DirectionFieldEnum? focusField;

  @override
  String toString() {
    return 'HomeSearchRouteArgs{key: $key, mode: $mode, query: $query, origin: $origin, destination: $destination, focusField: $focusField}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! HomeSearchRouteArgs) return false;
    return key == other.key &&
        mode == other.mode &&
        query == other.query &&
        origin == other.origin &&
        destination == other.destination &&
        focusField == other.focusField;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      mode.hashCode ^
      query.hashCode ^
      origin.hashCode ^
      destination.hashCode ^
      focusField.hashCode;
}

/// generated route for
/// [_i3.InfoDetailsPage]
class InfoDetailsRoute extends _i8.PageRouteInfo<void> {
  const InfoDetailsRoute({List<_i8.PageRouteInfo>? children})
    : super(InfoDetailsRoute.name, initialChildren: children);

  static const String name = 'InfoDetailsRoute';

  static _i8.PageInfo page = _i8.PageInfo(
    name,
    builder: (data) {
      return _i8.WrappedRoute(child: const _i3.InfoDetailsPage());
    },
  );
}

/// generated route for
/// [_i4.InfoSuggestionPage]
class InfoSuggestionRoute extends _i8.PageRouteInfo<void> {
  const InfoSuggestionRoute({List<_i8.PageRouteInfo>? children})
    : super(InfoSuggestionRoute.name, initialChildren: children);

  static const String name = 'InfoSuggestionRoute';

  static _i8.PageInfo page = _i8.PageInfo(
    name,
    builder: (data) {
      return _i8.WrappedRoute(child: const _i4.InfoSuggestionPage());
    },
  );
}

/// generated route for
/// [_i5.OnboardingPage]
class OnboardingRoute extends _i8.PageRouteInfo<void> {
  const OnboardingRoute({List<_i8.PageRouteInfo>? children})
    : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static _i8.PageInfo page = _i8.PageInfo(
    name,
    builder: (data) {
      return _i8.WrappedRoute(child: const _i5.OnboardingPage());
    },
  );
}

/// generated route for
/// [_i6.SplashPage]
class SplashRoute extends _i8.PageRouteInfo<void> {
  const SplashRoute({List<_i8.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i8.PageInfo page = _i8.PageInfo(
    name,
    builder: (data) {
      return _i8.WrappedRoute(child: const _i6.SplashPage());
    },
  );
}

/// generated route for
/// [_i7.WelcomePage]
class WelcomeRoute extends _i8.PageRouteInfo<void> {
  const WelcomeRoute({List<_i8.PageRouteInfo>? children})
    : super(WelcomeRoute.name, initialChildren: children);

  static const String name = 'WelcomeRoute';

  static _i8.PageInfo page = _i8.PageInfo(
    name,
    builder: (data) {
      return _i8.WrappedRoute(child: const _i7.WelcomePage());
    },
  );
}
