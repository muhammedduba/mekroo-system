sealed class SettingsEvent {
  //region Screen
  factory SettingsEvent.started() = SettingsStartedEvent;

  //endregion Screen

  //region Settings
  factory SettingsEvent.transferChanged(double minutes) = SettingsTransferChangedEvent;
  factory SettingsEvent.exportPressed() = SettingsExportPressedEvent;

  //endregion Settings
}

//region Screen
class SettingsStartedEvent implements SettingsEvent {
  SettingsStartedEvent();
}

//endregion Screen

//region Settings
/// "مدة التبديل (بالدقائق)"
class SettingsTransferChangedEvent implements SettingsEvent {
  final double minutes;

  SettingsTransferChangedEvent(this.minutes);
}

/// "تصدير شبكة المسارات"
class SettingsExportPressedEvent implements SettingsEvent {
  SettingsExportPressedEvent();
}

//endregion Settings
