import 'package:equatable/equatable.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';

class WelcomeState extends Equatable {
  final String selectedCityKey;
  final List<String> cities;
  final StateAppEnum status;

  const WelcomeState({
    required this.selectedCityKey,
    required this.cities,
    required this.status,
  });

  static const List<String> defaultSyrianCities = [
    AppStrings.cityAleppo,
    AppStrings.cityDamascus,
    AppStrings.cityRifDimashq,
    AppStrings.cityHoms,
    AppStrings.cityHama,
    AppStrings.cityLatakia,
    AppStrings.cityTartus,
    AppStrings.cityIdlib,
    AppStrings.cityDaraa,
    AppStrings.cityAsSuwayda,
    AppStrings.cityQuneitra,
    AppStrings.cityDeirEzZor,
    AppStrings.cityRaqqa,
    AppStrings.cityAlHasakah,
  ];

  factory WelcomeState.defaultObj() {
    return const WelcomeState(
      selectedCityKey: AppStrings.cityAleppo,
      cities: defaultSyrianCities,
      status: StateAppEnum.initial,
    );
  }

  WelcomeState copyWith({
    String? selectedCityKey,
    List<String>? cities,
    StateAppEnum? status,
  }) {
    return WelcomeState(
      selectedCityKey: selectedCityKey ?? this.selectedCityKey,
      cities: cities ?? this.cities,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [selectedCityKey, cities, status];
}
