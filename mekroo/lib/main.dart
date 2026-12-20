import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mekroo/app.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/core/services/app_bindings_services.dart';

Future<void> main() async {
  /// Ensures Flutter engine is initialized before using plugins or services.
  WidgetsFlutterBinding.ensureInitialized();

  /// Init GetStorage
  await GetStorage.init();

  /// Init AppPreferences
  await AppPreferenceStorage.init();

  /// Set screen on vertical mode
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  /// Init Global Bindings
  AppBindingsServices().dependencies();

  runApp(const App());
}
