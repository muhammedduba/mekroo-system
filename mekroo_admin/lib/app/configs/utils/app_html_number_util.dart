import 'package:mekroo_admin/app/configs/enums/app_number_validity_enum.dart';

import 'app_number_parser.dart';

/// How Chrome reads an `<input type="number">` before a form submits (the city modal).
///
/// Unlike [AppNumberParser.jsNumber] (what React's `onChange` receives), this is the HTML "valid
/// floating-point number": "+5", "5." and "1e" are refused, ".5" and "1e+1" are accepted.
abstract class AppHtmlNumberUtil {
  static final RegExp _validFloat = RegExp(r'^-?(\d+(\.\d+)?|\.\d+)([eE][-+]?\d+)?$');

  /// The characters Chrome lets the user type into a number field.
  static final RegExp typedCharacters = RegExp(r'[0-9.+\-eE]');

  static const int _arabicIndicZero = 0x0660;
  static const int _easternArabicIndicZero = 0x06F0;
  static const int _westernZero = 0x30;
  static const int _digitCount = 10;

  /// The value of a valid number text, or null.
  static double? parse(String text) => _validFloat.hasMatch(text) ? double.parse(text) : null;

  /// Arabic-Indic digits typed into a number field become Western digits, as Chrome converts them.
  static String normalizeDigits(String text) {
    return String.fromCharCodes(text.runes.map(_westernDigit));
  }

  /// A `min` / `max` as Chrome writes it in Arabic: Arabic-Indic digits, an ASCII minus ("-٨٥").
  static String localizedLimit(double limit) {
    final western = AppNumberParser.format(limit);
    return String.fromCharCodes(
      western.runes.map((rune) => _isWesternDigit(rune) ? rune - _westernZero + _arabicIndicZero : rune),
    );
  }

  /// The first rule a required number field breaks, in the browser's order (bad input, missing, range).
  static AppNumberValidityEnum validity(String text, {required double min, required double max}) {
    if (text.isEmpty) return AppNumberValidityEnum.valueMissing;

    final value = parse(text);
    if (value == null) return AppNumberValidityEnum.badInput;
    if (value > max) return AppNumberValidityEnum.rangeOverflow;
    if (value < min) return AppNumberValidityEnum.rangeUnderflow;
    return AppNumberValidityEnum.valid;
  }

  static int _westernDigit(int rune) {
    for (final zero in const [_arabicIndicZero, _easternArabicIndicZero]) {
      if (rune >= zero && rune < zero + _digitCount) return rune - zero + _westernZero;
    }
    return rune;
  }

  static bool _isWesternDigit(int rune) => rune >= _westernZero && rune < _westernZero + _digitCount;
}
