import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../helpers/reference_reader.dart';

/// `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa` → `AARRGGBB` (the Dart `Color` literal order).
String _cssHexToArgb(String hex) {
  var value = hex.substring(1).toUpperCase();
  if (value.length == 3 || value.length == 4) {
    value = value.split('').map((c) => '$c$c').join();
  }
  if (value.length == 6) return 'FF$value';
  return '${value.substring(6)}${value.substring(0, 6)}';
}

void main() {
  final hexPattern = RegExp(r'#[0-9a-fA-F]{3,8}\b');
  // The formatter may wrap a long declaration: `Color(\n    0xFF2E9D52,\n  )`.
  final colorLiteral = RegExp(r'Color\(\s*0x([0-9A-Fa-f]{8}),?\s*\)');

  final cssColors = hexPattern.allMatches(ReferenceReader.globalsCss).map((m) => _cssHexToArgb(m.group(0)!)).toSet();
  const inlinePageColors = {'#34a853', '#32ade6', '#e7ede9'};
  // Chrome's own stylesheet, drawn by the original: the `::-webkit-color-swatch` border of `input[type=color]`
  const browserDefaultColors = {'#777777'};
  final expected = {...cssColors, ...inlinePageColors.map(_cssHexToArgb), ...browserDefaultColors.map(_cssHexToArgb)};

  final declared = colorLiteral
      .allMatches(ReferenceReader.project('lib/app/configs/theme/app_colors.dart'))
      .map((m) => m.group(1)!.toUpperCase())
      .toList();

  test('globals.css has the 127 distinct colors the spec counts', () {
    expect(cssColors.length, 127);
  });

  test('every original color is declared in AppColors, and nothing else', () {
    expect(declared.toSet().difference(expected), isEmpty, reason: 'colors not in the original');
    expect(expected.difference(declared.toSet()), isEmpty, reason: 'original colors missing from AppColors');
  });

  test('each color value is declared exactly once', () {
    expect(declared.length, declared.toSet().length);
  });

  test('inline page.tsx colors are present', () {
    expect(AppColors.brand, const Color(0xFF34A853));
    expect(AppColors.demoRouteBlue, const Color(0xFF32ADE6));
    expect(AppColors.donutTrack, const Color(0xFFE7EDE9));
  });

  test('route tints keep the RGB and use the original hex alpha suffixes', () {
    const route = Color(0xFF32ADE6);
    expect(route.tint15, const Color(0x1532ADE6));
    expect(route.tint16, const Color(0x1632ADE6));
  });
}
