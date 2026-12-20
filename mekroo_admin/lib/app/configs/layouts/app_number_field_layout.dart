import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mekroo_admin/app/configs/utils/app_number_parser.dart';

import 'app_text_field_layout.dart';

/// `<input type="number">` with the original `onChange`: `Math.max(min, Math.min(max, Number(value)))`.
///
/// Like the React controlled input, the text is replaced by the committed value as soon as
/// `Number(text)` differs from it (500 → 120) or the field is emptied; a text JS cannot parse
/// yet ("-", "1e") is kept and not committed. Arrow Up / Down step the value.
///
/// With [clampsTyping] false the typed value is sent as is (`Number(value)` without `Math.max/min`), and
/// only the arrows stay within [min] / [max], like `min` / `max` attributes in Chrome (the transfer time).
class AppNumberFieldLayout extends StatefulWidget {
  final String? label;
  final double value;
  final ValueChanged<double> onChanged;
  final double? min;
  final double? max;
  final double step;
  final bool dense;
  final String? semanticsLabel;
  final bool clampsTyping;
  final double? fontSize;

  const AppNumberFieldLayout({
    super.key,
    this.label,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.dense = false,
    this.semanticsLabel,
    this.clampsTyping = true,
    this.fontSize,
  });

  @override
  State<AppNumberFieldLayout> createState() => _AppNumberFieldLayoutState();
}

class _AppNumberFieldLayoutState extends State<AppNumberFieldLayout> {
  static final RegExp _allowed = RegExp(r'[-+0-9.eExXa-fA-FInity]');

  late final TextEditingController _controller = TextEditingController(text: AppNumberParser.format(widget.value));
  final FocusNode _focusNode = FocusNode();

  @override
  void didUpdateWidget(covariant AppNumberFieldLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An outside change (another field, the map…) shows the new value unless the text already means it.
    if (AppNumberParser.jsNumber(_controller.text) != widget.value) {
      _setText(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _setText(double value) {
    final text = AppNumberParser.format(value);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _changed(String text) {
    final number = AppNumberParser.jsNumber(text);
    if (number == null) return;

    final committed = widget.clampsTyping ? AppNumberParser.clamp(number, min: widget.min, max: widget.max) : number;
    if (committed != number || text.trim().isEmpty) _setText(committed);
    if (committed != widget.value) widget.onChanged(committed);
  }

  /// Steps from what the field shows, so fast repeated keys never use a value the parent has not rebuilt yet.
  void _stepBy(int direction) {
    final current = AppNumberParser.jsNumber(_controller.text) ?? widget.value;
    final next = AppNumberParser.clamp(
      AppNumberParser.step(current, widget.step, direction),
      min: widget.min,
      max: widget.max,
    );
    _setText(next);
    if (next != current) widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _stepBy(1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _stepBy(-1),
      },
      child: AppTextFieldLayout(
        label: widget.label,
        value: _controller.text,
        onChanged: _changed,
        controller: _controller,
        focusNode: _focusNode,
        dense: widget.dense,
        semanticsLabel: widget.semanticsLabel,
        fontSize: widget.fontSize,
        // Digits and the minus sign read left to right, aligned to the start of the RTL page like the original input.
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
        keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(_allowed)],
      ),
    );
  }
}
