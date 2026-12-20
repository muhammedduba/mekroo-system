import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/enums/app_screen_enum.dart';

void main() {
  test('bands match the CSS media queries at every edge', () {
    final expected = {
      320.0: AppScreenEnum.mobile,
      650.0: AppScreenEnum.mobile,
      651.0: AppScreenEnum.tablet,
      1000.0: AppScreenEnum.tablet,
      1001.0: AppScreenEnum.laptop,
      1200.0: AppScreenEnum.laptop,
      1201.0: AppScreenEnum.desktop,
      1549.0: AppScreenEnum.desktop,
      1550.0: AppScreenEnum.wide,
      2560.0: AppScreenEnum.wide,
    };
    expected.forEach((width, screen) => expect(AppBreakpoints.of(width), screen, reason: '$width'));
  });

  test('max-width queries cascade like CSS', () {
    expect(AppBreakpoints.isMobile(650), isTrue);
    expect(AppBreakpoints.isMobile(651), isFalse);

    expect(AppBreakpoints.isTabletDown(650), isTrue);
    expect(AppBreakpoints.isTabletDown(1000), isTrue);
    expect(AppBreakpoints.isTabletDown(1001), isFalse);

    expect(AppBreakpoints.isLaptopDown(650), isTrue);
    expect(AppBreakpoints.isLaptopDown(1200), isTrue);
    expect(AppBreakpoints.isLaptopDown(1201), isFalse);

    expect(AppBreakpoints.isWide(1549), isFalse);
    expect(AppBreakpoints.isWide(1550), isTrue);
  });

  test('every width from 320 to 2560 resolves to exactly the CSS band', () {
    for (var width = 320.0; width <= 2560; width++) {
      final expected = width <= 650
          ? AppScreenEnum.mobile
          : width <= 1000
          ? AppScreenEnum.tablet
          : width <= 1200
          ? AppScreenEnum.laptop
          : width >= 1550
          ? AppScreenEnum.wide
          : AppScreenEnum.desktop;
      expect(AppBreakpoints.of(width), expected);
    }
  });
}
