import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_urls.dart';
import 'package:mekroo/app/configs/enums/app_governorate_enum.dart';
import 'package:mekroo/app/configs/enums/place_type_enum.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/core/api/api_provider.dart';
import 'package:mekroo/app/core/error/app_failures.dart';
import 'package:mekroo/app/features/home/data/models/direction_query_model.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/data/models/route_plan_model.dart';

import 'home_repository.dart';

/// Places and routes from the Mekroo API, for the selected governorate.
///
/// Until the server is online the calls are answered by the in-app mock
/// server (7 microbus lines per governorate), see [AppUrls.useMockBackend].
/// Recent places stay on the phone, for the session.
class HomeRemoteRepository implements HomeRepository {
  static const int _maxRecentPlaces = 10;

  List<PlaceModel>? _recentPlaces;
  String? _recentGovernorate;

  String get _governorate => AppGovernorateEnum.fromKey(AppPreferenceStorage.getSelectedCity()).name;

  @override
  Future<Either<Failure, List<PlaceModel>>> getRecentPlaces() async {
    final governorate = _governorate;
    if (_recentPlaces != null && _recentGovernorate == governorate) return Right(List.unmodifiable(_recentPlaces!));

    // First visit: the main stations of the city.
    final result = await _getPlaces(governorate, {'popular': true});
    return result.map((places) {
      _recentPlaces = [...places];
      _recentGovernorate = governorate;
      return List.unmodifiable(places);
    });
  }

  @override
  Future<Either<Failure, List<PlaceModel>>> searchPlaces(String query) async {
    if (query.trim().isEmpty) return const Right([]);
    return _getPlaces(_governorate, {'search': query.trim()});
  }

  @override
  Future<void> saveRecentPlace(PlaceModel place) async {
    if (place.type != PlaceTypeEnum.place) return;

    final recent = _recentPlaces ??= [];
    recent
      ..removeWhere((item) => item.id == place.id)
      ..insert(0, place);
    if (recent.length > _maxRecentPlaces) recent.removeLast();
  }

  @override
  Future<Either<Failure, RoutePlanModel>> getRoutePlan(DirectionQueryModel query) {
    final completer = Completer<Either<Failure, RoutePlanModel>>();

    ApiProvider.post(
      token: AppConstants.emptyText,
      url: AppUrls.routePlan,
      data: {
        'governorate': _governorate,
        'origin': {'lat': query.origin.point.latitude, 'lng': query.origin.point.longitude},
        'destination': {'lat': query.destination.point.latitude, 'lng': query.destination.point.longitude},
      },
      onSuccess: (body) {
        try {
          final data = (body as Map<String, dynamic>)['data'] as Map<String, dynamic>;
          completer.complete(Right(RoutePlanModel.fromJson(data)));
        } catch (_) {
          completer.complete(Left(ServerFailure()));
        }
      },
      onError: (message) => completer.complete(Left(ServerFailure(message: _readable(message)))),
    );
    return completer.future;
  }

  Future<Either<Failure, List<PlaceModel>>> _getPlaces(String governorate, Map<String, dynamic> query) {
    final completer = Completer<Either<Failure, List<PlaceModel>>>();

    ApiProvider.get(
      token: AppConstants.emptyText,
      url: AppUrls.governoratePlaces(governorate),
      queryParameters: query,
      onSuccess: (body) {
        try {
          final data = (body as Map<String, dynamic>)['data'] as List;
          completer.complete(Right([for (final place in data) PlaceModel.fromJson(place as Map<String, dynamic>)]));
        } catch (_) {
          completer.complete(Left(ServerFailure()));
        }
      },
      onError: (message) => completer.complete(Left(ServerFailure(message: _readable(message)))),
    );
    return completer.future;
  }

  /// Errors come as "status|message": keep the message.
  static String? _readable(String message) {
    final text = message.contains('|') ? message.substring(message.indexOf('|') + 1) : message;
    return text.isEmpty ? null : text;
  }
}
