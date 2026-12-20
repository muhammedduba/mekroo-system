import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/enums/network_validation_enum.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';

/// The server rules of `reference/web/app/api/network/route.ts`, applied to a raw `{revision, data}` body.
///
/// First the Zod schema (types, ranges, lengths, color, status), then the integrity checks
/// (unique ids, existing city, active routes with two points or more). Unknown keys are ignored,
/// like Zod. String lengths count UTF-16 code units, like JavaScript.
abstract class NetworkValidator {
  static final RegExp _color = RegExp(r'^#[0-9a-f]{6}$', caseSensitive: false);

  static const int _nameMinLength = 1;

  static NetworkValidationEnum validate(Map<String, dynamic> body) {
    if (!_isSchemaValid(body)) return NetworkValidationEnum.invalidFields;
    if (!_isIntegrityValid(body['data'] as Map<String, dynamic>)) return NetworkValidationEnum.invalidIntegrity;
    return NetworkValidationEnum.valid;
  }

  //region Schema
  static bool _isSchemaValid(Map<String, dynamic> body) {
    final revision = body['revision'];
    if (!_isInt(revision) || (revision as num) < 0) return false;

    final data = body['data'];
    if (data is! Map<String, dynamic>) return false;

    final cities = data['cities'];
    if (cities is! List || cities.length > AppConstants.maxCities || !cities.every(_isCity)) return false;

    final routes = data['routes'];
    if (routes is! List || routes.length > AppConstants.maxRoutes || !routes.every(_isRoute)) return false;

    return _inRange(data['transfer'], AppConstants.transferMin, AppConstants.transferMax);
  }

  static bool _isCity(Object? city) {
    return city is Map<String, dynamic> &&
        city['id'] is String &&
        _hasLength(city['name'], _nameMinLength, AppConstants.nameMaxLength) &&
        _inRange(city['lat'], AppConstants.latMin, AppConstants.latMax) &&
        _inRange(city['lng'], AppConstants.lngMin, AppConstants.lngMax);
  }

  static bool _isRoute(Object? route) {
    if (route is! Map<String, dynamic>) return false;

    final color = route['color'];
    final status = route['status'];
    final nodes = route['nodes'];

    return route['id'] is String &&
        route['cityId'] is String &&
        _hasLength(route['name'], _nameMinLength, AppConstants.nameMaxLength) &&
        _hasLength(route['code'], _nameMinLength, AppConstants.codeMaxLength) &&
        color is String &&
        _color.hasMatch(color) &&
        status is String &&
        RouteStatusEnum.values.any((value) => value.name == status) &&
        _inRange(route['speed'], AppConstants.speedMin, AppConstants.speedMax) &&
        nodes is List &&
        nodes.length <= AppConstants.maxPoints &&
        nodes.every(_isPoint);
  }

  /// Point names have a maximum but no minimum (`z.string().max(100)`).
  static bool _isPoint(Object? point) {
    return point is Map<String, dynamic> &&
        point['id'] is String &&
        _hasLength(point['name'], 0, AppConstants.nameMaxLength) &&
        _inRange(point['lat'], AppConstants.latMin, AppConstants.latMax) &&
        _inRange(point['lng'], AppConstants.lngMin, AppConstants.lngMax) &&
        _inRange(point['stop'], AppConstants.stopMin, AppConstants.stopMax);
  }

  static bool _inRange(Object? value, double min, double max) {
    return value is num && value.isFinite && value >= min && value <= max;
  }

  static bool _isInt(Object? value) => value is num && value.isFinite && value == value.truncate();

  static bool _hasLength(Object? value, int min, int max) =>
      value is String && value.length >= min && value.length <= max;

  //endregion Schema

  //region Integrity
  static bool _isIntegrityValid(Map<String, dynamic> data) {
    final cities = (data['cities'] as List).cast<Map<String, dynamic>>();
    final routes = (data['routes'] as List).cast<Map<String, dynamic>>();

    final cityIds = {for (final city in cities) city['id'] as String};
    final routeIds = {for (final route in routes) route['id'] as String};
    if (cityIds.length != cities.length || routeIds.length != routes.length) return false;

    return !routes.any(
      (route) =>
          !cityIds.contains(route['cityId']) ||
          (route['status'] == RouteStatusEnum.active.name &&
              (route['nodes'] as List).length < AppConstants.minActivePoints),
    );
  }

  //endregion Integrity
}
