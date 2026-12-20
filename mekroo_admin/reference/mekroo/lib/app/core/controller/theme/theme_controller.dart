import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';

import 'theme_event.dart';
import 'theme_state.dart';

class ThemeController extends GetxController {
  //region State
  final state = ThemeState.defaultObj().obs;

  //endregion State

  //region Lifecycle
  @override
  void onInit() {
    super.onInit();
    on(event: ThemeEvent.loadSavedTheme());
  }

  //endregion Lifecycle

  //region Public Functions
  void on({required ThemeEvent event}) {
    if (event is ChangeThemeEvent) {
      _changeThemeEvent(event);
    } else if (event is ToggleThemeEvent) {
      _toggleThemeEvent(event);
    } else if (event is LoadSavedThemeEvent) {
      _loadSavedThemeEvent(event);
    }
  }

  //endregion Public Functions

  //region Private Functions
  void _loadSavedThemeEvent(LoadSavedThemeEvent event) {
    final saved = AppPreferenceStorage.getThemeMode();
    AppThemeType type = AppThemeType.light;
    ThemeMode mode = ThemeMode.light;

    if (saved == 'light') {
      type = AppThemeType.light;
      mode = ThemeMode.light;
    } else if (saved == 'dark') {
      type = AppThemeType.dark;
      mode = ThemeMode.dark;
    }

    state(state.value.copyWith(themeMode: mode, currentThemeType: type));
    Get.changeThemeMode(mode);
  }

  void _changeThemeEvent(ChangeThemeEvent event) async {
    ThemeMode mode;
    String modeString;

    switch (event.type) {
      case AppThemeType.light:
        mode = ThemeMode.light;
        modeString = 'light';
        break;
      case AppThemeType.dark:
        mode = ThemeMode.dark;
        modeString = 'dark';
        break;
      case AppThemeType.system:
        mode = ThemeMode.system;
        modeString = 'system';
        break;
    }

    await AppPreferenceStorage.saveThemeMode(modeString);
    state(state.value.copyWith(themeMode: mode, currentThemeType: event.type));
    Get.changeThemeMode(mode);
  }

  void _toggleThemeEvent(ToggleThemeEvent event) {
    if (state.value.currentThemeType == AppThemeType.light) {
      on(event: ThemeEvent.changeTheme(AppThemeType.dark));
    } else {
      on(event: ThemeEvent.changeTheme(AppThemeType.light));
    }
  }
  //endregion Private Functions
}
