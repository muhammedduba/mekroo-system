import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/app_number_validity_enum.dart';
import 'package:mekroo_admin/app/configs/utils/app_html_number_util.dart';

/// Cases measured in Chrome (`--lang=ar`) on `<input type="number" step="any" required min="-85" max="85">`.
void main() {
  group('AppHtmlNumberUtil.parse', () {
    test('accepts the forms Chrome accepts', () {
      expect(AppHtmlNumberUtil.parse('34.73'), 34.73);
      expect(AppHtmlNumberUtil.parse('.5'), 0.5);
      expect(AppHtmlNumberUtil.parse('05'), 5);
      expect(AppHtmlNumberUtil.parse('1E1'), 10);
      expect(AppHtmlNumberUtil.parse('1e+1'), 10);
      expect(AppHtmlNumberUtil.parse('1e-1'), 0.1);
      expect(AppHtmlNumberUtil.parse('-.5'), -0.5);
      expect(AppHtmlNumberUtil.parse('1e5'), 100000);
    });

    test('refuses the forms Chrome reports as bad input', () {
      for (final text in ['1e', '-', '.', '+5', '5-', '5.', 'e', '--1', '1.2.3']) {
        expect(AppHtmlNumberUtil.parse(text), isNull, reason: text);
      }
    });
  });

  group('AppHtmlNumberUtil.validity', () {
    AppNumberValidityEnum lat(String text) => AppHtmlNumberUtil.validity(text, min: -85, max: 85);

    test('in the browser order: bad input, missing, overflow, underflow', () {
      expect(lat('1e'), AppNumberValidityEnum.badInput);
      expect(lat(''), AppNumberValidityEnum.valueMissing);
      expect(lat('90'), AppNumberValidityEnum.rangeOverflow);
      expect(lat('1e5'), AppNumberValidityEnum.rangeOverflow);
      expect(lat('-90'), AppNumberValidityEnum.rangeUnderflow);
      expect(lat('-85.5'), AppNumberValidityEnum.rangeUnderflow);
    });

    test('the limits themselves are valid', () {
      expect(lat('85'), AppNumberValidityEnum.valid);
      expect(lat('-85'), AppNumberValidityEnum.valid);
      expect(lat('34.73'), AppNumberValidityEnum.valid);
    });

    test('each rule has the message of Arabic Chrome', () {
      expect(AppNumberValidityEnum.valid.messageKey, isNull);
      for (final value in AppNumberValidityEnum.values.skip(1)) {
        expect(value.messageKey, isNotNull);
      }
    });
  });

  group('AppHtmlNumberUtil digits', () {
    test('limits are written like Chrome: Arabic-Indic digits, an ASCII minus', () {
      expect(AppHtmlNumberUtil.localizedLimit(85), '٨٥');
      expect(AppHtmlNumberUtil.localizedLimit(-85), '-٨٥');
      expect(AppHtmlNumberUtil.localizedLimit(180), '١٨٠');
      expect(AppHtmlNumberUtil.localizedLimit(-180), '-١٨٠');
    });

    test('typed Arabic-Indic digits become Western digits', () {
      expect(AppHtmlNumberUtil.normalizeDigits('٣٤.٧٣'), '34.73');
      expect(AppHtmlNumberUtil.normalizeDigits('۵'), '5');
      expect(AppHtmlNumberUtil.normalizeDigits('-1e5'), '-1e5');
    });

    test('only number characters can be typed', () {
      expect(AppHtmlNumberUtil.typedCharacters.hasMatch('5'), isTrue);
      expect(AppHtmlNumberUtil.typedCharacters.hasMatch('e'), isTrue);
      expect(AppHtmlNumberUtil.typedCharacters.hasMatch('-'), isTrue);
      expect(AppHtmlNumberUtil.typedCharacters.hasMatch('x'), isFalse);
      expect(AppHtmlNumberUtil.typedCharacters.hasMatch('I'), isFalse);
    });
  });
}
