import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';

import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingController extends GetxController {
  //region Constructors
  final StackRouter _router;
  OnboardingController(this._router);
  //endregion Constructors

  //region Controllers & State
  final PageController pageController = PageController();
  final state = OnboardingState.defaultObj().obs;
  //endregion Controllers & State

  //region Lifecycle
  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
  //endregion Lifecycle

  //region Public Functions
  void on({required OnboardingEvent event}) {
    if (event is OnboardingPageChangedEvent) {
      _pageChangedEvent(event);
    } else if (event is OnboardingNextPageEvent) {
      _nextPageEvent(event);
    } else if (event is OnboardingPreviousPageEvent) {
      _previousPageEvent(event);
    } else if (event is OnboardingGetStartedEvent) {
      _getStartedEvent(event);
    }
  }
  //endregion Public Functions

  //region Private Functions
  void _pageChangedEvent(OnboardingPageChangedEvent event) {
    state(state.value.copyWith(currentPage: event.page));
  }

  void _nextPageEvent(OnboardingNextPageEvent event) {
    if (state.value.isLastPage) {
      on(event: OnboardingEvent.getStarted());
    } else {
      pageController.nextPage(
        duration: const Duration(milliseconds: AppConstants.duration300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _previousPageEvent(OnboardingPreviousPageEvent event) {
    if (!state.value.isFirstPage) {
      pageController.previousPage(
        duration: const Duration(milliseconds: AppConstants.duration300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _getStartedEvent(OnboardingGetStartedEvent event) {
    _router.replace(const WelcomeRoute());
  }
  //endregion Private Functions
}
