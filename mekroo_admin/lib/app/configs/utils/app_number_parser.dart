import 'dart:math' as math;

/// Number semantics of the original `<input type="number">` handlers: `Math.max(min, Math.min(max, Number(value)))`.
abstract class AppNumberParser {
  static final RegExp _decimal = RegExp(r'^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$');
  static final RegExp _radix = RegExp(r'^0([xXoObB])([0-9a-fA-F]+)$');
  static final RegExp _infinity = RegExp(r'^[+-]?Infinity$');

  /// Port of JS `Number(text)`; `null` stands for `NaN` (an incomplete or invalid text).
  static double? jsNumber(String text) {
    final value = text.trim();
    if (value.isEmpty) return 0;

    if (_infinity.hasMatch(value)) {
      return value.startsWith('-') ? double.negativeInfinity : double.infinity;
    }

    final radix = _radix.firstMatch(value);
    if (radix != null) {
      final base = switch (radix.group(1)!.toLowerCase()) {
        'x' => 16,
        'o' => 8,
        _ => 2,
      };
      return int.tryParse(radix.group(2)!, radix: base)?.toDouble();
    }

    if (!_decimal.hasMatch(value)) return null;
    return double.tryParse(value);
  }

  /// `Math.max(min, Math.min(max, value))`; a missing bound does not clamp.
  static double clamp(double value, {double? min, double? max}) {
    var result = value;
    if (max != null) result = math.min(max, result);
    if (min != null) result = math.max(min, result);
    return result;
  }

  /// JS-like number text: `20`, `0.5`, `36.205` (no trailing `.0`).
  static String format(double value) {
    if (value.isInfinite) return value.isNegative ? '-Infinity' : 'Infinity';
    if (value == value.truncateToDouble() && value.abs() < 1e21) return value.toInt().toString();
    return value.toString();
  }

  /// `stepUp()` / `stepDown()`: adds [step] in [direction] and rounds to the step decimals.
  static double step(double value, double step, int direction) {
    final decimals = _decimalsOf(step);
    final next = value + step * direction;
    return double.parse(next.toStringAsFixed(math.max(decimals, _decimalsOf(value))));
  }

  static int _decimalsOf(double value) {
    final text = format(value);
    final dot = text.indexOf('.');
    return dot < 0 || text.contains('e') ? 0 : text.length - dot - 1;
  }
}
