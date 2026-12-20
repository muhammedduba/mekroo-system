import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/enums/app_field_style_enum.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

import 'app_focus_ring_layout.dart';

/// `label` + `input`: an 11px label with the field 7px below it.
///
/// Variants: [dense] (`.details input`: 10px text, 9px padding) and [AppTextFieldStyleEnum.bare]
/// (transparent, no border; [padding] gives `.point-top input` 4px 0 or `.search input` 12px 8px).
/// The value is controlled like a React input: [value] in, [onChanged] out.
class AppTextFieldLayout extends StatefulWidget {
  final String? label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? placeholder;
  final int? maxLength;
  final bool autofocus;
  final TextDirection? textDirection;
  final TextAlign textAlign;
  final bool dense;
  final AppTextFieldStyleEnum style;
  final EdgeInsetsGeometry? padding;
  final String? semanticsLabel;
  final ValueChanged<String>? onSubmitted;

  /// Text size when the field sits inside a `<label>` it does not draw itself (a table cell): 11px.
  final double? fontSize;

  /// Used by fields built on top of this one (number field) that drive the text themselves.
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;

  const AppTextFieldLayout({
    super.key,
    this.label,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.maxLength,
    this.autofocus = false,
    this.textDirection,
    this.textAlign = TextAlign.start,
    this.dense = false,
    this.style = AppTextFieldStyleEnum.outlined,
    this.padding,
    this.semanticsLabel,
    this.onSubmitted,
    this.fontSize,
    this.controller,
    this.focusNode,
    this.inputFormatters,
    this.keyboardType,
  });

  @override
  State<AppTextFieldLayout> createState() => _AppTextFieldLayoutState();
}

class _AppTextFieldLayoutState extends State<AppTextFieldLayout> {
  late final TextEditingController _ownController = TextEditingController(text: widget.value);
  late final FocusNode _ownFocusNode = FocusNode();

  TextEditingController get _controller => widget.controller ?? _ownController;

  FocusNode get _focusNode => widget.focusNode ?? _ownFocusNode;

  @override
  void didUpdateWidget(covariant AppTextFieldLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Controlled value: an outside change replaces the text, typing does not (it already matches).
    if (widget.controller == null && _ownController.text != widget.value) {
      _ownController.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _ownController.dispose();
    _ownFocusNode.dispose();
    super.dispose();
  }

  bool get _isOutlined => widget.style == AppTextFieldStyleEnum.outlined;

  EdgeInsetsGeometry get _padding {
    if (widget.padding != null) return widget.padding!;
    return EdgeInsets.all(widget.dense ? AppDimensions.paddingOrMargin9 : AppDimensions.paddingOrMargin11);
  }

  @override
  Widget build(BuildContext context) {
    // `.details input` is 10px; any other input in a `<label>` inherits its 11px (`font:inherit`)
    final fontSize =
        widget.fontSize ??
        (widget.dense ? AppDimensions.fontSize10 : (widget.label != null ? AppDimensions.fontSize11 : null));
    // The input line is the browser's `normal` line, so the field is as tall as the original (padding + line + border)
    final textStyle = AppTextStyle.normalLine(AppTextStyle.field.copyWith(fontSize: fontSize));

    Widget field = AppFocusRingLayout.forNode(
      focusNode: _focusNode,
      keyboardOnly: false,
      radius: _isOutlined ? AppDimensions.radius8 : AppDimensions.radius3,
      child: DecoratedBox(
        decoration: _isOutlined
            ? BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radius8),
                border: Border.all(color: AppColors.fieldBorder, width: AppDimensions.border1),
              )
            : const BoxDecoration(color: AppColors.transparent),
        // The 1px border is outside the padding (`box-sizing:border-box` counts it in the height)
        child: Padding(
          padding: EdgeInsets.all(_isOutlined ? AppDimensions.border1 : AppDimensions.paddingOrMargin0),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: widget.autofocus,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            maxLength: widget.maxLength,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            textDirection: widget.textDirection,
            textAlign: widget.textAlign,
            inputFormatters: widget.inputFormatters,
            keyboardType: widget.keyboardType,
            style: textStyle,
            cursorColor: AppColors.focus,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: _padding,
              hintText: widget.placeholder,
              hintStyle: textStyle.copyWith(
                color: AppColors.fieldText.withValues(alpha: AppConstants.placeholderOpacity),
              ),
              hintTextDirection: widget.textDirection,
              counterText: AppConstants.emptyText,
            ),
          ),
        ),
      ),
    );

    // `<label>text<input/></label>`: the label names the field, so it is read once, with the field
    final semanticsLabel = widget.semanticsLabel ?? widget.label;
    if (semanticsLabel != null) {
      field = Semantics(label: semanticsLabel, textField: true, child: field);
    }

    if (widget.label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppDimensions.paddingOrMargin7,
      children: [
        ExcludeSemantics(child: Text(widget.label!, style: AppTextStyle.label)),
        field,
      ],
    );
  }
}
