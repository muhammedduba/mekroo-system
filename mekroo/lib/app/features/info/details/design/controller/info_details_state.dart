import 'package:equatable/equatable.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

class InfoDetailsState extends Equatable {
  /// App version shown under the about text ("1.0"), empty until read.
  final String version;

  const InfoDetailsState({required this.version});

  factory InfoDetailsState.defaultObj() => const InfoDetailsState(version: AppConstants.emptyText);

  InfoDetailsState copyWith({String? version}) {
    return InfoDetailsState(version: version ?? this.version);
  }

  @override
  List<Object?> get props => [version];
}
