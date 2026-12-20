import 'package:auto_route/auto_route.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';
import 'package:url_launcher/url_launcher.dart';

import 'welcome_event.dart';
import 'welcome_state.dart';

class WelcomeController extends GetxController {
  //region Constructors
  final StackRouter _router;
  WelcomeController(this._router);
  //endregion Constructors

  //region State
  final state = WelcomeState.defaultObj().obs;
  //endregion State

  //region Public Functions
  void on({required WelcomeEvent event}) {
    if (event is WelcomeCitySelectedEvent) {
      _citySelectedEvent(event);
    } else if (event is WelcomeContinueEvent) {
      _continueEvent(event);
    } else if (event is WelcomeContactSupportEvent) {
      _contactSupportEvent(event);
    }
  }
  //endregion Public Functions

  //region Private Functions
  void _citySelectedEvent(WelcomeCitySelectedEvent event) {
    state(state.value.copyWith(selectedCityKey: event.cityKey));
  }

  /// The home map opens on the chosen governorate.
  Future<void> _continueEvent(WelcomeContinueEvent event) async {
    await AppPreferenceStorage.saveSelectedCity(state.value.selectedCityKey);
    _router.replace(const HomeMapRoute());
  }

  Future<void> _contactSupportEvent(WelcomeContactSupportEvent event) async {
    final String subject = AppStrings.supportEmailSubject.tr;
    final String body = AppStrings.supportEmailBody.tr;

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'mouhamaddouba025@gmail.com',
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        await launchUrl(emailUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Fallback
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    }
  }
  //endregion Private Functions
}
