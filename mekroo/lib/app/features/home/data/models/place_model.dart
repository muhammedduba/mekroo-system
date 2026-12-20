import 'package:equatable/equatable.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/place_type_enum.dart';

class PlaceModel extends Equatable {
  final String id;
  final String name;
  final String? address;
  final LatLng point;
  final PlaceTypeEnum type;

  const PlaceModel({
    required this.id,
    required this.name,
    required this.point,
    this.address,
    this.type = PlaceTypeEnum.place,
  });

  /// A place from the API: `{id, name, address, lat, lng}`.
  factory PlaceModel.fromJson(Map<String, dynamic> json) => PlaceModel(
        id: '${json['id']}',
        name: json['name'] as String? ?? AppConstants.emptyText,
        address: json['address'] as String?,
        point: LatLng((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
      );

  factory PlaceModel.currentLocation(LatLng point) => PlaceModel(
        id: 'current_location',
        name: AppConstants.emptyText,
        point: point,
        type: PlaceTypeEnum.currentLocation,
      );

  factory PlaceModel.pinned(LatLng point) => PlaceModel(
        id: 'pinned_${point.latitude}_${point.longitude}',
        name: AppConstants.emptyText,
        point: point,
        type: PlaceTypeEnum.pinnedOnMap,
      );

  bool get isCurrentLocation => type == PlaceTypeEnum.currentLocation;

  /// Text shown for the place, special places use a translated label.
  String get label => switch (type) {
        PlaceTypeEnum.place => name,
        PlaceTypeEnum.currentLocation => AppStrings.myLocation.tr,
        PlaceTypeEnum.pinnedOnMap => AppStrings.pinnedLocation.tr,
      };

  @override
  List<Object?> get props => [id, name, address, point, type];
}
