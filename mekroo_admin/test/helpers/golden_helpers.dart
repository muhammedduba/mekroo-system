import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

/// The 4 golden widths (spec FR-018: 1600 stands for the ≥1550 band).
const List<double> kGoldenWidths = [650, 1000, 1200, 1600];

/// The 2 widths of the overlay and state goldens.
const List<double> kGoldenOverlayWidths = [650, 1600];

/// Viewport height of the screen goldens (whole pages, like the parity probe).
const double kGoldenScreenHeight = 1200;

/// Viewport height of the overlay and state goldens.
const double kGoldenOverlayHeight = 900;

bool _isIconFontLoaded = false;

/// Loads the bundled Alexandria / Arimo weights and the Lucide icon font, so goldens draw the real
/// glyphs instead of the test font's boxes.
Future<void> loadGoldenFonts() async {
  await preloadAppFonts();
  if (_isIconFontLoaded) return;
  final loader = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'));
  await loader.load();
  _isIconFontLoaded = true;
}

/// Boots the real app at [path] for a golden: demo data, offline map tiles (the map shows its own
/// background) and reduced motion, so the first settled frame is the final look.
Future<ShellHarness> pumpGolden(
  WidgetTester tester, {
  required String path,
  required double width,
  double height = kGoldenScreenHeight,
}) async {
  final harness = await pumpShellAt(tester, path: path, width: width, height: height, disableAnimations: true);
  await tester.pumpAndSettle();
  return harness;
}

/// The golden file of [name] at [width].
String goldenFile(String name, double width) => '$name/${name}_${width.toInt()}.png';
