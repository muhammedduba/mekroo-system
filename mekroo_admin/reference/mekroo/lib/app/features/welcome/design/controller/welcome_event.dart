sealed class WelcomeEvent {
  const WelcomeEvent();

  factory WelcomeEvent.citySelected(String cityKey) =>
      WelcomeCitySelectedEvent(cityKey);

  factory WelcomeEvent.continueToHome() => const WelcomeContinueEvent();

  factory WelcomeEvent.contactSupport() => const WelcomeContactSupportEvent();
}

final class WelcomeCitySelectedEvent extends WelcomeEvent {
  final String cityKey;
  const WelcomeCitySelectedEvent(this.cityKey);
}

final class WelcomeContinueEvent extends WelcomeEvent {
  const WelcomeContinueEvent();
}

final class WelcomeContactSupportEvent extends WelcomeEvent {
  const WelcomeContactSupportEvent();
}
