import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';

extension AppRouteFormatExtension on int {
  /// A distance in meters: "50 متر", "1.4 كم", "3 كم".
  String get asDistance {
    if (this < 1000) return AppStrings.distanceMeters.trParams({'value': '$this'});

    final kilometers = (this / 1000).toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
    return AppStrings.distanceKilometers.trParams({'value': kilometers});
  }

  /// A duration in minutes: "7 د".
  String get asMinutes => '$this ${AppStrings.minutesShort.tr}';
}
