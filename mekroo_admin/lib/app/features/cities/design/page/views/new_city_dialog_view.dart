import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/enums/app_number_validity_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_field_bubble_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_modal_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/utils/app_html_number_util.dart';
import 'package:mekroo_admin/app/configs/utils/app_number_parser.dart';
import 'package:mekroo_admin/app/configs/utils/show_app_dialog.dart';

/// "إضافة مدينة": the `.modal` form. Returns the trimmed name and the coordinates, or null when closed.
///
/// A click on the backdrop does not close it (as in the original); the X and Esc do.
Future<({String name, double lat, double lng})?> showNewCityDialog(BuildContext context) {
  return showAppDialog<({String name, double lat, double lng})>(
    context: context,
    builder: (_) => const NewCityDialogView(),
  );
}

/// `<form className="modal">`: "اسم المدينة" (required, 100 max), then "خط العرض" (required, −85..85, 34.73) and
/// "خط الطول" (required, −180..180, 36.71) side by side, submitted by the button or Enter.
///
/// The coordinates behave like `<input type="number" step="any">` in Chrome: only number characters can be typed,
/// and the submit checks the fields in order with the browser's messages.
class NewCityDialogView extends StatefulWidget {
  const NewCityDialogView({super.key});

  @override
  State<NewCityDialogView> createState() => _NewCityDialogViewState();
}

class _NewCityDialogViewState extends State<NewCityDialogView> {
  static final List<TextInputFormatter> _numberFormatters = [
    TextInputFormatter.withFunction(
      (oldValue, newValue) => newValue.copyWith(text: AppHtmlNumberUtil.normalizeDigits(newValue.text)),
    ),
    FilteringTextInputFormatter.allow(AppHtmlNumberUtil.typedCharacters),
  ];

  final _nameFocus = FocusNode();
  final _latFocus = FocusNode();
  final _lngFocus = FocusNode();
  String _name = AppConstants.emptyText;
  String _lat = AppNumberParser.format(AppConstants.defaultCityLat);
  String _lng = AppNumberParser.format(AppConstants.defaultCityLng);

  /// The field showing the browser's message (deviation D2), and the message.
  FocusNode? _invalid;
  String? _message;
  Timer? _bubbleTimer;

  @override
  void dispose() {
    _bubbleTimer?.cancel();
    _nameFocus.dispose();
    _latFocus.dispose();
    _lngFocus.dispose();
    super.dispose();
  }

  /// The browser blocks the submit at the first invalid field; a name of spaces passes it, then the original
  /// `if (!name) return` keeps the modal open.
  void _submit() {
    final checks = [
      (_nameFocus, _name.isEmpty ? AppStrings.fieldRequired.tr : null),
      (_latFocus, _numberMessage(_lat, min: AppConstants.latMin, max: AppConstants.latMax)),
      (_lngFocus, _numberMessage(_lng, min: AppConstants.lngMin, max: AppConstants.lngMax)),
    ];
    for (final (field, message) in checks) {
      if (message == null) continue;

      field.requestFocus();
      _bubbleTimer?.cancel();
      _bubbleTimer = Timer(const Duration(milliseconds: AppConstants.fieldRequiredDuration), _hideBubble);
      setState(() {
        _invalid = field;
        _message = message;
      });
      return;
    }
    if (_name.trim().isEmpty) return;

    Navigator.of(context)
        .pop((name: _name.trim(), lat: AppHtmlNumberUtil.parse(_lat)!, lng: AppHtmlNumberUtil.parse(_lng)!));
  }

  static String? _numberMessage(String text, {required double min, required double max}) {
    final validity = AppHtmlNumberUtil.validity(text, min: min, max: max);
    final limit = switch (validity) {
      AppNumberValidityEnum.rangeOverflow => max,
      AppNumberValidityEnum.rangeUnderflow => min,
      _ => null,
    };
    return validity.messageKey?.trParams({
      if (limit != null) AppConstants.limitParam: AppHtmlNumberUtil.localizedLimit(limit),
    });
  }

  void _hideBubble() {
    if (mounted && _invalid != null) setState(() => _invalid = null);
  }

  /// Typing in the field with the message hides it.
  void _edited(FocusNode field, VoidCallback update) {
    setState(() {
      update();
      if (_invalid == field) _invalid = null;
    });
  }

  String? _messageOf(FocusNode field) => _invalid == field ? _message : null;

  @override
  Widget build(BuildContext context) {
    return AppModalLayout(
      title: AppStrings.addCity.tr,
      onClose: () => Navigator.of(context).maybePop(),
      children: [
        AppFieldBubbleLayout(
          message: _messageOf(_nameFocus),
          child: AppTextFieldLayout(
            label: AppStrings.cityName.tr,
            value: _name,
            focusNode: _nameFocus,
            autofocus: true,
            maxLength: AppConstants.nameMaxLength,
            placeholder: AppStrings.cityNamePlaceholder.tr,
            onChanged: (value) => _edited(_nameFocus, () => _name = value),
            onSubmitted: (_) => _submit(),
          ),
        ),
        // `.two-col`
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimensions.gap10,
          children: [
            Expanded(
              child: _numberField(
                label: AppStrings.latitude.tr,
                value: _lat,
                focusNode: _latFocus,
                onChanged: (value) => _edited(_latFocus, () => _lat = value),
              ),
            ),
            Expanded(
              child: _numberField(
                label: AppStrings.longitude.tr,
                value: _lng,
                focusNode: _lngFocus,
                onChanged: (value) => _edited(_lngFocus, () => _lng = value),
              ),
            ),
          ],
        ),
        // `.modal .two-col` keeps a 10px bottom margin, and the inline-flex button's 20px adds to it
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin10),
          child: AppButtonLayout(
            label: AppStrings.createCity.tr,
            variant: AppButtonVariantEnum.primary,
            expanded: true,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }

  Widget _numberField({
    required String label,
    required String value,
    required FocusNode focusNode,
    required ValueChanged<String> onChanged,
  }) {
    return AppFieldBubbleLayout(
      message: _messageOf(focusNode),
      child: AppTextFieldLayout(
        label: label,
        value: value,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: (_) => _submit(),
        // Digits and the minus sign read left to right, aligned to the start of the RTL page like Chrome
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
        keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
        inputFormatters: _numberFormatters,
      ),
    );
  }
}
