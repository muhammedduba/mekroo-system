import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';

/// What a pointer move does on the map.
sealed class AppMapPressAction {
  const AppMapPressAction();
}

class AppMapPressNone extends AppMapPressAction {
  const AppMapPressNone();
}

/// Move the pressed pin under the pointer (`onMove(d.id, …)`).
class AppMapPressMovePin extends AppMapPressAction {
  final String pointId;

  const AppMapPressMovePin(this.pointId);
}

/// Pan by [delta] since the press (`C(unproject(d.cx - dx, d.cy - dy, z))`).
class AppMapPressPan extends AppMapPressAction {
  final Offset delta;

  const AppMapPressPan(this.delta);
}

/// The `onPointerDown` / `onPointerMove` / `onPointerUp` rules of the original `MapCanvas`, for one press.
class AppMapPressTracker {
  final AppMapModeEnum mode;
  final Offset start;

  /// The pin under the press (`closest('[data-node]')`), if any.
  final String? pointId;

  /// Moved more than [AppConstants.mapDragThreshold] px at some point.
  bool get isDrag => _isDrag;
  bool _isDrag = false;

  AppMapPressTracker.down({required this.mode, required this.start, this.pointId});

  AppMapPressAction move(Offset position) {
    final delta = position - start;
    if (delta.dx.abs() + delta.dy.abs() > AppConstants.mapDragThreshold) _isDrag = true;

    final id = pointId;
    if (id != null) return mode.canMovePins ? AppMapPressMovePin(id) : const AppMapPressNone();
    return _isDrag ? AppMapPressPan(delta) : const AppMapPressNone();
  }

  /// Whether the release adds a point there: a click (not a drag) off the pins, in add mode.
  bool up() => !_isDrag && pointId == null && mode.canAdd;
}
