import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/utils/app_number_parser.dart';

void main() {
  group('jsNumber follows JS Number()', () {
    const cases = <String, double?>{
      '': 0,
      '  ': 0,
      '5': 5,
      ' 5 ': 5,
      '+5': 5,
      '-5': -5,
      '1.5': 1.5,
      '.5': 0.5,
      '36.': 36,
      '1e3': 1000,
      '1E-2': 0.01,
      '0x10': 16,
      'Infinity': double.infinity,
      '-Infinity': double.negativeInfinity,
      '1.2.3': null,
      'abc': null,
      '-': null,
      '+': null,
      '1e': null,
      '1e-': null,
      '-0x10': null,
      '1 2': null,
    };

    cases.forEach((text, expected) {
      test('"$text" → $expected', () => expect(AppNumberParser.jsNumber(text), expected));
    });
  });

  group('clamp is Math.max(min, Math.min(max, value))', () {
    test('speed 1..120', () {
      expect(AppNumberParser.clamp(500, min: 1, max: 120), 120);
      expect(AppNumberParser.clamp(0, min: 1, max: 120), 1);
      expect(AppNumberParser.clamp(42, min: 1, max: 120), 42);
      expect(AppNumberParser.clamp(1000, min: 1, max: 120), 120);
    });

    test('latitude -85..85', () {
      expect(AppNumberParser.clamp(-90, min: -85, max: 85), -85);
      expect(AppNumberParser.clamp(36.2087, min: -85, max: 85), 36.2087);
    });

    test('no bounds: no clamp (settings transfer)', () {
      expect(AppNumberParser.clamp(-3), -3);
      expect(AppNumberParser.clamp(90), 90);
    });

    test('infinity clamps to the bound', () {
      expect(AppNumberParser.clamp(double.infinity, min: 0, max: 60), 60);
    });
  });

  test('format prints numbers like JS', () {
    expect(AppNumberParser.format(20), '20');
    expect(AppNumberParser.format(0.5), '0.5');
    expect(AppNumberParser.format(36.205), '36.205');
    expect(AppNumberParser.format(-85), '-85');
    expect(AppNumberParser.format(0.00001), '0.00001');
  });

  test('step rounds to the step decimals like stepUp/stepDown', () {
    expect(AppNumberParser.step(0.5, 0.5, 1), 1);
    expect(AppNumberParser.step(36.20501, 0.00001, 1), 36.20502);
    expect(AppNumberParser.step(36.2, 0.0001, -1), 36.1999);
    expect(AppNumberParser.step(20, 1, -1), 19);
  });
}
