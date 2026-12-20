import 'package:mekroo/app/configs/enums/suggestion_field_enum.dart';

sealed class InfoSuggestionEvent {
  const InfoSuggestionEvent();

  factory InfoSuggestionEvent.fieldChanged(SuggestionFieldEnum field, String value) =>
      InfoSuggestionFieldChangedEvent(field, value);

  factory InfoSuggestionEvent.sendPressed() => const InfoSuggestionSendPressedEvent();

  factory InfoSuggestionEvent.backPressed() => const InfoSuggestionBackPressedEvent();

  factory InfoSuggestionEvent.closePressed() => const InfoSuggestionClosePressedEvent();
}

final class InfoSuggestionFieldChangedEvent extends InfoSuggestionEvent {
  final SuggestionFieldEnum field;
  final String value;
  const InfoSuggestionFieldChangedEvent(this.field, this.value);
}

final class InfoSuggestionSendPressedEvent extends InfoSuggestionEvent {
  const InfoSuggestionSendPressedEvent();
}

/// Back to the details sheet.
final class InfoSuggestionBackPressedEvent extends InfoSuggestionEvent {
  const InfoSuggestionBackPressedEvent();
}

/// Closes every sheet, back to the map.
final class InfoSuggestionClosePressedEvent extends InfoSuggestionEvent {
  const InfoSuggestionClosePressedEvent();
}
