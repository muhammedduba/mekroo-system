import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/enums/app_screen_enum.dart';

/// The media queries of `globals.css`: `min-width:1550px`, `max-width:1200px`, `max-width:1000px`, `max-width:650px`.
///
/// Like CSS, they test the viewport width (not a container), and the `max-width` ones cascade:
/// a ≤1000 screen also gets the ≤1200 rules.
abstract class AppBreakpoints {
  static const double wide = 1550;
  static const double laptop = 1200;
  static const double tablet = 1000;
  static const double mobile = 650;

  static AppScreenEnum of(double width) {
    if (isMobile(width)) return AppScreenEnum.mobile;
    if (isTabletDown(width)) return AppScreenEnum.tablet;
    if (isLaptopDown(width)) return AppScreenEnum.laptop;
    if (isWide(width)) return AppScreenEnum.wide;
    return AppScreenEnum.desktop;
  }

  /// `@media(min-width:1550px)`
  static bool isWide(double width) => width >= wide;

  /// `@media(max-width:1200px)`
  static bool isLaptopDown(double width) => width <= laptop;

  /// `@media(max-width:1000px)`
  static bool isTabletDown(double width) => width <= tablet;

  /// `@media(max-width:650px)`
  static bool isMobile(double width) => width <= mobile;
}

extension AppBreakpointsX on BuildContext {
  double get _viewportWidth => MediaQuery.sizeOf(this).width;

  AppScreenEnum get screen => AppBreakpoints.of(_viewportWidth);

  bool get isWide => AppBreakpoints.isWide(_viewportWidth);

  bool get isLaptopDown => AppBreakpoints.isLaptopDown(_viewportWidth);

  bool get isTabletDown => AppBreakpoints.isTabletDown(_viewportWidth);

  bool get isMobile => AppBreakpoints.isMobile(_viewportWidth);
}
