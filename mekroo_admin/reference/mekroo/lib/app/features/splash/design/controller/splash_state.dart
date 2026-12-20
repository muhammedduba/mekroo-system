import 'package:mekroo/app/configs/enums/state_app_enum.dart';

class SplashState {
  final StateAppEnum status;

  SplashState({required this.status});

  factory SplashState.defaultObj() => SplashState(status: StateAppEnum.initial);

  bool get hasVanArrived => status != StateAppEnum.initial;

  SplashState copyWith({StateAppEnum? status}) {
    return SplashState(status: status ?? this.status);
  }
}
