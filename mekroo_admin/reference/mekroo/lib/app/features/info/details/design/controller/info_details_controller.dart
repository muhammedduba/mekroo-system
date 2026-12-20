import 'package:auto_route/auto_route.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/utils/toasts/messages_toasts.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'info_details_event.dart';
import 'info_details_state.dart';

class InfoDetailsController extends GetxController {
  //region Constructors
  InfoDetailsController(this._router);

  final StackRouter _router;

  //endregion Constructors

  //region State
  final state = InfoDetailsState.defaultObj().obs;

  //endregion State

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    _loadVersion();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required InfoDetailsEvent event}) {
    if (event is InfoDetailsSuggestionPressedEvent) {
      _suggestionPressedEvent(event);
    } else if (event is InfoDetailsOfflineMapsPressedEvent) {
      _offlineMapsPressedEvent(event);
    } else if (event is InfoDetailsRateAppPressedEvent) {
      _rateAppPressedEvent(event);
    } else if (event is InfoDetailsShareAppPressedEvent) {
      _shareAppPressedEvent(event);
    } else if (event is InfoDetailsClosePressedEvent) {
      _closePressedEvent(event);
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  void _suggestionPressedEvent(InfoDetailsSuggestionPressedEvent event) {
    _router.push(const InfoSuggestionRoute());
  }

  void _offlineMapsPressedEvent(InfoDetailsOfflineMapsPressedEvent event) {
    // TODO(info): download a governorate for offline use (MapLibre offline regions).
    showToast(AppStrings.comingSoon.tr);
  }

  void _rateAppPressedEvent(InfoDetailsRateAppPressedEvent event) {
    // TODO(info): open the store page once the app is published.
    showToast(AppStrings.comingSoon.tr);
  }

  void _shareAppPressedEvent(InfoDetailsShareAppPressedEvent event) {
    // TODO(info): share the store link once the app is published.
    showToast(AppStrings.comingSoon.tr);
  }

  void _closePressedEvent(InfoDetailsClosePressedEvent event) {
    _router.maybePop();
  }

  /// "1.0.0" in pubspec reads "1.0" on the screen.
  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (isClosed) return;
      state(state.value.copyWith(version: info.version.split('.').take(2).join('.')));
    } catch (_) {
      // Platform info unavailable: the version line stays hidden.
    }
  }

  /// endregion Private Functions
}
