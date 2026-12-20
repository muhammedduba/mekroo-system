import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

/// What a required `<input type="number" min max>` reports on submit, in the browser's order.
enum AppNumberValidityEnum {
  valid(messageKey: null),

  /// A typed text that is not a number ("1e", "-", "5."): the browser's `badInput`.
  badInput(messageKey: AppStrings.fieldBadNumber),
  valueMissing(messageKey: AppStrings.fieldRequired),
  rangeOverflow(messageKey: AppStrings.fieldRangeOverflow),
  rangeUnderflow(messageKey: AppStrings.fieldRangeUnderflow);

  const AppNumberValidityEnum({required this.messageKey});

  final String? messageKey;
}
