import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/theme/app_color_filters.dart';

void main() {
  test('saturate(.35) brightness(1.03): the W3C matrix scaled by the brightness', () {
    final m = AppColorFilters.matrix(saturation: 0.35, brightness: 1.03);

    expect(m[0], closeTo((0.213 + 0.787 * 0.35) * 1.03, 1e-9));
    expect(m[1], closeTo((0.715 - 0.715 * 0.35) * 1.03, 1e-9));
    expect(m[6], closeTo((0.715 + 0.285 * 0.35) * 1.03, 1e-9));
    expect(m[12], closeTo((0.072 + 0.928 * 0.35) * 1.03, 1e-9));
    expect(m.sublist(15), [0, 0, 0, 1, 0]);
  });

  test('grays keep their tone and only brighten by 3%', () {
    final m = AppColorFilters.matrix(saturation: 0.35, brightness: 1.03);
    for (final row in [0, 5, 10]) {
      expect(m[row] + m[row + 1] + m[row + 2], closeTo(1.03, 1e-9));
    }
  });

  test('saturate(1) brightness(1) is the identity', () {
    final m = AppColorFilters.matrix(saturation: 1, brightness: 1);
    expect(m[0], closeTo(1, 1e-9));
    expect(m[6], closeTo(1, 1e-9));
    expect(m[12], closeTo(1, 1e-9));
    expect(m[1], closeTo(0, 1e-9));
  });
}
