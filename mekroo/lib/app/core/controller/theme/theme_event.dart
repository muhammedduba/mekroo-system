import 'theme_state.dart';

abstract class ThemeEvent {
  factory ThemeEvent.changeTheme(AppThemeType type) = ChangeThemeEvent;
  factory ThemeEvent.toggleTheme() = ToggleThemeEvent;
  factory ThemeEvent.loadSavedTheme() = LoadSavedThemeEvent;
}

class ChangeThemeEvent implements ThemeEvent {
  final AppThemeType type;
  ChangeThemeEvent(this.type);
}

class ToggleThemeEvent implements ThemeEvent {
  ToggleThemeEvent();
}

class LoadSavedThemeEvent implements ThemeEvent {
  LoadSavedThemeEvent();
}
