import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/enums/app_location_status_enum.dart';

class AppLocationResult {
  final AppLocationStatusEnum status;
  final LatLng? position;

  const AppLocationResult._(this.status, this.position);

  const AppLocationResult.success(LatLng position) : this._(AppLocationStatusEnum.success, position);

  const AppLocationResult.failure(AppLocationStatusEnum status) : this._(status, null);

  bool get isSuccess => position != null;
}

/// Device location, asking for the permission when needed.
class AppLocationService {
  Future<AppLocationResult> getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const AppLocationResult.failure(AppLocationStatusEnum.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const AppLocationResult.failure(AppLocationStatusEnum.permissionDenied);
      }
      if (permission == LocationPermission.deniedForever) {
        return const AppLocationResult.failure(AppLocationStatusEnum.permissionDeniedForever);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: AppConstants.locationTimeoutSeconds),
        ),
      );
      return AppLocationResult.success(LatLng(position.latitude, position.longitude));
    } catch (_) {
      return _lastKnownLocation();
    }
  }

  /// Fallback when a fresh fix fails (timeout, indoor...).
  Future<AppLocationResult> _lastKnownLocation() async {
    try {
      final position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        return AppLocationResult.success(LatLng(position.latitude, position.longitude));
      }
    } catch (_) {
      // Not supported on this platform.
    }
    return const AppLocationResult.failure(AppLocationStatusEnum.unavailable);
  }
}
