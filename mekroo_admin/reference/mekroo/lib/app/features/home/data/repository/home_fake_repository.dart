import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/enums/app_governorate_enum.dart';
import 'package:mekroo/app/configs/enums/place_type_enum.dart';
import 'package:mekroo/app/configs/enums/route_leg_type_enum.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/core/error/app_failures.dart';
import 'package:mekroo/app/features/home/data/models/direction_query_model.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/data/models/route_leg_model.dart';
import 'package:mekroo/app/features/home/data/models/route_plan_model.dart';

import 'home_repository.dart';

// TODO(backend): replace with the API implementation of [HomeRepository] (search, recent places, route planning)
//  and swap the registration in AppBindingsServices. Everything below is dummy data for the design.
/// Dummy places and routes used to build and review the design.
///
/// Places are laid out around the selected governorate so the demo works in
/// every city, recent places are kept in memory for the session.
class HomeFakeRepository implements HomeRepository {
  static const Duration _searchLatency = Duration(milliseconds: AppConstants.duration150);
  static const Duration _routeLatency = Duration(milliseconds: AppConstants.duration300);
  static const int _maxRecentPlaces = 10;

  static const List<_FakePlace> _places = [
    _FakePlace('mogambo', 'دوار الموكامبو', 'الموكامبو', 0.0170, -0.0165),
    _FakePlace('razi_hospital', 'مشفى الرازي', 'حي الجامعة', 0.0105, -0.0120),
    _FakePlace('rahman_mosque', 'جامع الرحمن', 'الشهباء', 0.0200, -0.0260),
    _FakePlace('saadallah_square', 'ساحة سعد الله الجابري', 'وسط المدينة', 0.0055, 0.0150),
    _FakePlace('bab_al_faraj', 'باب الفرج', 'وسط المدينة', 0.0015, 0.0190),
    _FakePlace('citadel', 'القلعة', 'المدينة القديمة', -0.0030, 0.0290),
    _FakePlace('sabil_park', 'حديقة السبيل', 'السبيل', 0.0185, 0.0050),
    _FakePlace('sheikh_maqsoud', 'دوار الشيخ مقصود', 'الشيخ مقصود', 0.0290, 0.0180),
    _FakePlace('jamiliyeh', 'موقف الجميلية', 'الجميلية', 0.0080, 0.0040),
  ];

  static const List<String> _initialRecentIds = ['mogambo', 'razi_hospital', 'rahman_mosque'];

  List<PlaceModel>? _recentPlaces;

  LatLng get _cityCenter => AppGovernorateEnum.fromKey(AppPreferenceStorage.getSelectedCity()).center;

  List<PlaceModel> get _allPlaces {
    final center = _cityCenter;
    return [for (final place in _places) place.toModel(center)];
  }

  List<PlaceModel> get _recent {
    return _recentPlaces ??= [
      for (final id in _initialRecentIds) _allPlaces.firstWhere((place) => place.id == id),
    ];
  }

  @override
  Future<Either<Failure, List<PlaceModel>>> getRecentPlaces() async {
    return Right(List.unmodifiable(_recent));
  }

  @override
  Future<Either<Failure, List<PlaceModel>>> searchPlaces(String query) async {
    await Future.delayed(_searchLatency);

    final needle = _normalize(query);
    if (needle.isEmpty) return const Right([]);

    return Right([
      for (final place in _allPlaces)
        if (_normalize(place.name).contains(needle) || _normalize(place.address ?? AppConstants.emptyText).contains(needle))
          place,
    ]);
  }

  @override
  Future<void> saveRecentPlace(PlaceModel place) async {
    if (place.type != PlaceTypeEnum.place) return;

    _recent
      ..removeWhere((recent) => recent.id == place.id)
      ..insert(0, place);
    if (_recent.length > _maxRecentPlaces) _recent.removeLast();
  }

  @override
  Future<Either<Failure, RoutePlanModel>> getRoutePlan(DirectionQueryModel query) async {
    await Future.delayed(_routeLatency);

    final from = query.origin.point;
    final to = query.destination.point;
    final board = _along(from, to, 0.06);
    final transfer = _along(from, to, 0.5);

    return Right(
      RoutePlanModel(
        legs: [
          RouteLegModel(
            type: RouteLegTypeEnum.walk,
            distanceMeters: 50,
            durationMinutes: 3,
            points: [from, board],
          ),
          RouteLegModel(
            type: RouteLegTypeEnum.ride,
            name: 'باص القلعة',
            lineCode: 'A/6',
            distanceMeters: 1400,
            durationMinutes: 7,
            lineIndex: 0,
            stops: const ['ساحة الجامعة', 'ادونيس', 'فيض', 'باب جنين', 'سبع بحرات', 'قلعة'],
            points: _streetPath(board, transfer),
          ),
          RouteLegModel(
            type: RouteLegTypeEnum.ride,
            name: 'دائري شمالي',
            lineCode: 'A/1',
            distanceMeters: 1500,
            durationMinutes: 5,
            lineIndex: 1,
            stops: const ['كرة', 'فيض', 'بستان القصر', 'الجلوم', 'ساحة سعدالله', 'مشفى الرازي', 'الجامعة'],
            points: _streetPath(transfer, to),
          ),
        ],
      ),
    );
  }

  /// Point at [fraction] of the way from [from] to [to].
  static LatLng _along(LatLng from, LatLng to, double fraction) {
    return LatLng(
      lerpDouble(from.latitude, to.latitude, fraction)!,
      lerpDouble(from.longitude, to.longitude, fraction)!,
    );
  }

  /// Street-like path: alternating east-west and north-south blocks.
  static List<LatLng> _streetPath(LatLng from, LatLng to) {
    const blocks = 3;
    final points = [from];

    for (var block = 1; block <= blocks; block++) {
      final next = _along(from, to, block / blocks);
      points
        ..add(LatLng(points.last.latitude, next.longitude))
        ..add(next);
    }
    return points;
  }

  /// Arabic friendly matching: ignores diacritics, tatweel and letter variants.
  static String _normalize(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[\u064B-\u0652\u0640]'), AppConstants.emptyText)
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }
}

class _FakePlace {
  final String id;
  final String name;
  final String address;

  /// Offset from the governorate center, in degrees.
  final double latitudeOffset;
  final double longitudeOffset;

  const _FakePlace(this.id, this.name, this.address, this.latitudeOffset, this.longitudeOffset);

  PlaceModel toModel(LatLng center) => PlaceModel(
        id: id,
        name: name,
        address: address,
        point: LatLng(center.latitude + latitudeOffset, center.longitude + longitudeOffset),
      );
}
