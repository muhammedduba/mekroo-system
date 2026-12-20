import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/configs/extensions/app_json_number_extension.dart';

/// A city of the network: its map center.
class CityModel extends Equatable {
  final String id;
  final String name;
  final double lat;
  final double lng;

  const CityModel({required this.id, required this.name, required this.lat, required this.lng});

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  /// Keys in the original order.
  Map<String, Object?> toJson() => {'id': id, 'name': name, 'lat': lat.toJsonNumber(), 'lng': lng.toJsonNumber()};

  CityModel copyWith({String? name, double? lat, double? lng}) {
    return CityModel(id: id, name: name ?? this.name, lat: lat ?? this.lat, lng: lng ?? this.lng);
  }

  @override
  List<Object?> get props => [id, name, lat, lng];
}
