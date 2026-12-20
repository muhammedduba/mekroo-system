import 'package:equatable/equatable.dart';

import 'place_model.dart';

class DirectionQueryModel extends Equatable {
  final PlaceModel origin;
  final PlaceModel destination;

  const DirectionQueryModel({required this.origin, required this.destination});

  DirectionQueryModel swapped() => DirectionQueryModel(origin: destination, destination: origin);

  @override
  List<Object?> get props => [origin, destination];
}
