import 'package:flutter/material.dart';

abstract class AppConstants {
  /// API Constant
  static const int receiveUrlTimeout = 60;
  static const int connectUrlTimeout = 60;
  static const int maxExceptionMessageLength = 100;

  /// Max Lines
  static const int maxLines01 = 01;
  static const int maxLines03 = 03;
  static const int maxLines08 = 08;
  static const int maxLines10 = 10;
  static const int maxLines12 = 12;

  /// Constant Global widget
  static const String emptyText = '';

  /// Hero tag
  static const String signInHero = 'signInHero';
  static const String signUpHero = 'signUpHero';

  /// Constant Border
  static const double border1_5 = 1.5;
  static const double border1_2 = 1.2;

  /// Constant opacity
  static const double opacity00 = 0.0;
  static const double opacity0_06 = 0.06;
  static const double opacity0_08 = 0.08;
  static const double opacity0_1 = 0.1;
  static const double opacity0_15 = 0.15;
  static const double opacity0_2 = 0.2;
  static const double opacity0_3 = 0.3;
  static const double opacity0_4 = 0.4;
  static const double opacity0_5 = 0.5;
  static const double opacity0_6 = 0.6;
  static const double opacity0_7 = 0.7;
  static const double opacity0_9 = 0.9;
  static const double opacity01 = 1.0;

  /// Constant duration
  static const int duration00 = 0;
  static const int duration01 = 1;
  static const int duration02 = 2;
  static const int duration05 = 5;
  static const int duration15 = 15;
  static const int duration60 = 60;
  static const int duration100 = 100;
  static const int duration150 = 150;
  static const int duration200 = 200;
  static const int duration250 = 250;
  static const int duration300 = 300;
  static const int duration350 = 350;
  static const int duration400 = 400;
  static const int duration500 = 500;
  static const int duration600 = 600;
  static const int duration800 = 800;
  static const int duration1000 = 1000;
  static const int duration1200 = 1200;
  static const int duration2500 = 2500;
  static const int duration2000 = 2000;
  static const int duration40000 = 40000;

  /// Splash timeline (milliseconds)
  static const int splashIntroDuration = 600;
  static const int splashDriveDelay = 200;
  static const int splashDriveDuration = 2000;
  static const int splashSettleDuration = 700;
  static const int splashLoadingDuration = 1200;

  /// Home map
  /// Syria bounding box (degrees) the map is locked to, with a small margin.
  static const double mapSyriaSouth = 32.20;
  static const double mapSyriaNorth = 37.45;
  static const double mapSyriaWest = 35.55;
  static const double mapSyriaEast = 42.50;

  /// Zoom levels: the governorate on open, a single place, street level.
  static const double mapCityZoom = 13.0;
  static const double mapFocusZoom = 16.0;
  static const double mapRouteMaxZoom = 16.0;
  static const double mapMaxZoom = 19.0;

  /// Camera flight (milliseconds).
  static const int mapCameraDuration = 900;

  /// Search typing debounce and location request timeout.
  static const int searchDebounceDuration = 250;
  static const int locationTimeoutSeconds = 15;

  /// Delay between two list items appearing, and how many items get staggered.
  static const int listStaggerDelay = 40;
  static const int listStaggerMaxItems = 8;

  /// Route sheet timeline, in fractions of the sheet progress (0 collapsed, 1 expanded):
  /// the timeline folds first, then the details of every stop fade in one after another.
  static const double routeSheetDetailsStart = 0.5;
  static const double routeSheetDetailsSpan = 0.35;
  static const double routeSheetDetailsStagger = 0.07;

  /// Route sheet spring when it settles after a drag, and the fling speed
  /// (sheet progress per second) that decides the direction on its own.
  static const double routeSheetSpringStiffness = 420.0;
  static const double routeSheetSpringDampingRatio = 0.92;
  static const double routeSheetFlingVelocity = 1.5;

  /// Sheets pages: dragged further than this share of their height, or flung
  /// down faster than this (pixels per second), they close.
  static const double sheetDismissFraction = 0.25;
  static const double sheetDismissVelocity = 700.0;

  /// Size of a sheet while another sheet is open above it.
  static const double sheetBehindScale = 0.94;

  /// Half opening (radians) of the arrow heads on the timeline connectors.
  static const double timelineArrowAngle = 0.6;

  /// Constant offsets
  static const Offset offset10 = Offset(10, 10);
  static const Offset offset00 = Offset(0, 0);
  static const Offset offset0_1 = Offset(0, -1);

  /// Constant Tween
  static const double tween00 = 0;
  static const double tween0_9 = 0.9;
  static const double tween1_1 = 1.1;
  static const double tween12 = 12;

  /// Constant dash
  static const double dash20 = 20;
  static const double dash40 = 40;

  /// index
  static const int index00 = 00;
  static const int index01 = 01;
  static const int index03 = 03;
  static const int index05 = 05;
  static const int index08 = 08;

  static const String appName = 'Mekroo';
  static const String dotlessI = 'ı';

  static const int tabsPlanner = 03;
  static const int tabsProfile = 03;
  static const int tabsSettings = 03;

  /// Thickness
  static const double thickness01 = 01;
  static const double thickness02 = 02;
  static const double thickness03 = 03;
  static const double thickness04 = 04;

  /// Durations
  static const List<int> listDuration = [2, 5, 10, 20, 30, 60, 90];
}
