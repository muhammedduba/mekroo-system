import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_field_bubble_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_modal_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/utils/show_app_dialog.dart';

/// "مسار جديد": the `.modal` form. Returns the typed name and code, or null when closed.
///
/// A click on the backdrop does not close it (as in the original); the X and Esc do.
Future<({String name, String code})?> showNewRouteDialog(BuildContext context) {
  return showAppDialog<({String name, String code})>(context: context, builder: (_) => const NewRouteDialogView());
}

/// `<form className="modal">`: "اسم المسار" (required, 100 max) and "رمز المسار" (required, 20 max, left to
/// right), submitted by the button or Enter.
class NewRouteDialogView extends StatefulWidget {
  const NewRouteDialogView({super.key});

  @override
  State<NewRouteDialogView> createState() => _NewRouteDialogViewState();
}

class _NewRouteDialogViewState extends State<NewRouteDialogView> {
  final _nameFocus = FocusNode();
  final _codeFocus = FocusNode();
  String _name = AppConstants.emptyText;
  String _code = AppConstants.emptyText;

  /// The field showing the required bubble (deviation D2), if any.
  FocusNode? _missing;
  Timer? _bubbleTimer;

  @override
  void dispose() {
    _bubbleTimer?.cancel();
    _nameFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  /// `required` blocks the submit at the first empty field; a name of spaces passes it, then the original
  /// `if (!name) return` keeps the modal open.
  void _submit() {
    final missing = _name.isEmpty ? _nameFocus : (_code.isEmpty ? _codeFocus : null);
    if (missing != null) {
      missing.requestFocus();
      _bubbleTimer?.cancel();
      _bubbleTimer = Timer(const Duration(milliseconds: AppConstants.fieldRequiredDuration), _hideBubble);
      setState(() => _missing = missing);
      return;
    }
    if (_name.trim().isEmpty) return;

    Navigator.of(context).pop((name: _name.trim(), code: _code.trim()));
  }

  void _hideBubble() {
    if (mounted && _missing != null) setState(() => _missing = null);
  }

  @override
  Widget build(BuildContext context) {
    return AppModalLayout(
      title: AppStrings.addRouteTitle.tr,
      onClose: () => Navigator.of(context).maybePop(),
      children: [
        AppFieldBubbleLayout(
          message: _missing == _nameFocus ? AppStrings.fieldRequired.tr : null,
          child: AppTextFieldLayout(
            label: AppStrings.routeName.tr,
            value: _name,
            focusNode: _nameFocus,
            autofocus: true,
            maxLength: AppConstants.nameMaxLength,
            placeholder: AppStrings.routeNamePlaceholder.tr,
            onChanged: (value) => setState(() {
              _name = value;
              if (_missing == _nameFocus) _missing = null;
            }),
            onSubmitted: (_) => _submit(),
          ),
        ),
        AppFieldBubbleLayout(
          message: _missing == _codeFocus ? AppStrings.fieldRequired.tr : null,
          child: AppTextFieldLayout(
            label: AppStrings.routeCode.tr,
            value: _code,
            focusNode: _codeFocus,
            maxLength: AppConstants.codeMaxLength,
            textDirection: TextDirection.ltr,
            placeholder: AppStrings.routeCodePlaceholder.tr,
            onChanged: (value) => setState(() {
              _code = value;
              if (_missing == _codeFocus) _missing = null;
            }),
            onSubmitted: (_) => _submit(),
          ),
        ),
        // The inline-flex button's `margin-top:20px` adds to the label's 20px bottom margin (no collapsing)
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin20),
          child: AppButtonLayout(
            label: AppStrings.createRoute.tr,
            variant: AppButtonVariantEnum.primary,
            expanded: true,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}
