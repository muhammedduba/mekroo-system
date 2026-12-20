import 'dart:ui';

import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// The header `.save-state` pill: `dirty ? unsaved : revision ? saved : initial`.
enum SaveStateEnum {
  unsaved(textKey: AppStrings.saveStateUnsaved, dotColor: AppColors.unsaved),
  saved(textKey: AppStrings.saveStateSaved, dotColor: AppColors.live),
  initial(textKey: AppStrings.saveStateInitial, dotColor: AppColors.live);

  const SaveStateEnum({required this.textKey, required this.dotColor});

  final String textKey;
  final Color dotColor;
}
