import 'dart:io';

/// Reads the read-only original sources under `reference/` (tests run from the repository root).
abstract class ReferenceReader {
  static String get globalsCss => _read('reference/web/app/globals.css');

  static String get pageTsx => _read('reference/web/app/page.tsx');

  static String get layoutTsx => _read('reference/web/app/layout.tsx');

  /// Reads a project file, e.g. `lib/app/configs/theme/app_colors.dart`.
  static String project(String path) => _read(path);

  static String _read(String path) => File(path).readAsStringSync();
}
