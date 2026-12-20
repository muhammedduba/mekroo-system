import 'package:flutter/services.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

/// What the pointer does on the route map (`MapCanvas` `editable` and `add`).
enum AppMapModeEnum {
  /// The routes screen and the phone preview: pan only.
  readOnly(AppStrings.mapNoteView, SystemMouseCursors.grab),

  /// The editor: pins can be dragged.
  editable(AppStrings.mapNoteEdit, SystemMouseCursors.grab),

  /// The editor with "إضافة نقطة" on: pins can be dragged and a click adds a point (`.map.adding`).
  adding(AppStrings.mapNoteAdd, SystemMouseCursors.precise);

  /// The `.map-note` text.
  final String noteKey;

  /// The `.map` cursor: grab, or crosshair while adding.
  final MouseCursor cursor;

  const AppMapModeEnum(this.noteKey, this.cursor);

  bool get canMovePins => this != AppMapModeEnum.readOnly;

  bool get canAdd => this == AppMapModeEnum.adding;
}
