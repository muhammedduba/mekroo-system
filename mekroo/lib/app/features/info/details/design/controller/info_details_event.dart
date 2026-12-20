sealed class InfoDetailsEvent {
  const InfoDetailsEvent();

  factory InfoDetailsEvent.suggestionPressed() => const InfoDetailsSuggestionPressedEvent();

  factory InfoDetailsEvent.offlineMapsPressed() => const InfoDetailsOfflineMapsPressedEvent();

  factory InfoDetailsEvent.rateAppPressed() => const InfoDetailsRateAppPressedEvent();

  factory InfoDetailsEvent.shareAppPressed() => const InfoDetailsShareAppPressedEvent();

  factory InfoDetailsEvent.closePressed() => const InfoDetailsClosePressedEvent();
}

final class InfoDetailsSuggestionPressedEvent extends InfoDetailsEvent {
  const InfoDetailsSuggestionPressedEvent();
}

final class InfoDetailsOfflineMapsPressedEvent extends InfoDetailsEvent {
  const InfoDetailsOfflineMapsPressedEvent();
}

final class InfoDetailsRateAppPressedEvent extends InfoDetailsEvent {
  const InfoDetailsRateAppPressedEvent();
}

final class InfoDetailsShareAppPressedEvent extends InfoDetailsEvent {
  const InfoDetailsShareAppPressedEvent();
}

final class InfoDetailsClosePressedEvent extends InfoDetailsEvent {
  const InfoDetailsClosePressedEvent();
}
