import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/animation.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_drive_motion.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';

import 'splash_event.dart';
import 'splash_state.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  //region Constructors
  SplashController(this._router);

  //endregion Constructors

  //region State
  final state = SplashState.defaultObj().obs;

  //endregion State

  //region Animations
  static const Duration _introDuration = Duration(
    milliseconds: AppConstants.splashIntroDuration,
  );
  static const Duration _driveDelay = Duration(
    milliseconds: AppConstants.splashDriveDelay,
  );

  final AppDriveMotion driveMotion = const AppDriveMotion(
    distance: AppDimensions.splashVanDriveDistance,
    driveDuration: Duration(milliseconds: AppConstants.splashDriveDuration),
    settleDuration: Duration(milliseconds: AppConstants.splashSettleDuration),
  );

  /// Single timeline for the whole scene: floor/brand intro, then the van drive and settle.
  late final AnimationController animationController = AnimationController(
    vsync: this,
    duration: _driveDelay + driveMotion.totalDuration,
  );

  late final Animation<double> introAnimation = CurvedAnimation(
    parent: animationController,
    curve: Interval(
      0,
      _introDuration.inMilliseconds /
          animationController.duration!.inMilliseconds,
      curve: Curves.easeOut,
    ),
  );

  /// Current van pose (position along the floor axis, body pitch and road vibration).
  AppDriveFrame get driveFrame {
    final elapsed = animationController.duration! * animationController.value;
    return driveMotion.frameAt(elapsed - _driveDelay);
  }

  //endregion Animations
  Timer? _loadingTimer;
  final StackRouter _router;

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    animationController.addStatusListener(_animationStatusListener);
  }

  @override
  void onReady() {
    super.onReady();
    on(event: SplashEvent.started());
  }

  @override
  void onClose() {
    _loadingTimer?.cancel();
    animationController.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required SplashEvent event}) {
    if (event is SplashStartedEvent) {
      _startedEvent(event);
    } else if (event is SplashVanArrivedEvent) {
      _vanArrivedEvent(event);
    } else if (event is SplashLoadingFinishedEvent) {
      _loadingFinishedEvent(event);
    }
  }

  /// region Private Functions
  void _animationStatusListener(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      on(event: SplashEvent.vanArrived());
    }
  }

  /// *** endregion Public Functions *** ///

  /// function to start the animation
  void _startedEvent(SplashStartedEvent event) {
    if (state.value.status != StateAppEnum.initial) return;

    animationController.forward(from: 0);
  }

  /// function to start the animation when the van arrives
  void _vanArrivedEvent(SplashVanArrivedEvent event) {
    if (state.value.status != StateAppEnum.initial) return;

    state(state.value.copyWith(status: StateAppEnum.loading));

    _loadingTimer?.cancel();
    _loadingTimer = Timer(
      const Duration(milliseconds: AppConstants.splashLoadingDuration),
      () => on(event: SplashEvent.loadingFinished()),
    );
  }

  /// function to start the animation when the loading is finished
  void _loadingFinishedEvent(SplashLoadingFinishedEvent event) {
    if (state.value.status != StateAppEnum.loading) return;

    state(state.value.copyWith(status: StateAppEnum.success));
    _router.replace(const OnboardingRoute());
  }
}
