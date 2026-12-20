import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';

import 'app_animated_value.dart';

/// A number that counts up to [value] (and then to each new value), written with [decimals] decimals
/// like `toFixed`, or rounded when [decimals] is 0.
///
/// [separator] follows the number in its own style (the space of `5.5 <small>كم</small>`), and
/// [suffix] follows in [suffixStyle] (the `<small>` unit or `%`). Both stay in one paragraph, so the
/// RTL text orders them like the browser does. Screen readers always get the final text.
class AppCountUpText extends StatelessWidget {
  final num value;
  final int decimals;
  final TextStyle style;
  final String separator;
  final String suffix;
  final TextStyle? suffixStyle;
  final TextAlign? textAlign;

  const AppCountUpText({
    super.key,
    required this.value,
    this.decimals = 0,
    required this.style,
    this.separator = AppConstants.emptyText,
    this.suffix = AppConstants.emptyText,
    this.suffixStyle,
    this.textAlign,
  });

  static String format(num value, int decimals) =>
      decimals == 0 ? value.round().toString() : value.toStringAsFixed(decimals);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${format(value, decimals)}$separator$suffix',
      child: ExcludeSemantics(
        child: AppAnimatedValue(
          value: value.toDouble(),
          builder: (context, current) => Text.rich(
            TextSpan(
              text: '${format(current, decimals)}$separator',
              style: style,
              children: [if (suffix.isNotEmpty) TextSpan(text: suffix, style: suffixStyle)],
            ),
            textAlign: textAlign,
          ),
        ),
      ),
    );
  }
}
