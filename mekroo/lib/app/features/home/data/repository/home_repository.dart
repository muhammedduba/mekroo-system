import 'package:dartz/dartz.dart';
import 'package:mekroo/app/core/error/app_failures.dart';
import 'package:mekroo/app/features/home/data/models/direction_query_model.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/data/models/route_plan_model.dart';

/// Places and routes used by the map and the search screens.
abstract class HomeRepository {
  Future<Either<Failure, List<PlaceModel>>> getRecentPlaces();

  Future<Either<Failure, List<PlaceModel>>> searchPlaces(String query);

  Future<Either<Failure, RoutePlanModel>> getRoutePlan(DirectionQueryModel query);

  Future<void> saveRecentPlace(PlaceModel place);
}
