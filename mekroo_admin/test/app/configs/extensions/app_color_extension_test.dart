import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';

void main() {
  test('a #rrggbb route color becomes the opaque color', () {
    expect('#32ade6'.hexColor, const Color(0xFF32ADE6));
    expect('#34a853'.hexColor, const Color(0xFF34A853));
    expect('#000000'.hexColor, const Color(0xFF000000));
  });
}
