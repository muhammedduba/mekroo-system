import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';

/// Outcome of a location request, with the message to show when it failed.
enum AppLocationStatusEnum {
  success(AppConstants.emptyText),
  serviceDisabled(AppStrings.locationServiceDisabled),
  permissionDenied(AppStrings.locationPermissionDenied),
  permissionDeniedForever(AppStrings.locationPermissionDeniedForever),
  unavailable(AppStrings.locationUnavailable);

  const AppLocationStatusEnum(this.messageKey);

  final String messageKey;
}
