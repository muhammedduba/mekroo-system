import 'dart:ui' show Rect;

import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';

sealed class RouteEditEvent {
  //region Screen
  factory RouteEditEvent.started() = RouteEditStartedEvent;
  factory RouteEditEvent.backPressed() = RouteEditBackPressedEvent;
  factory RouteEditEvent.cameraChanged({required LatLng center, required double zoom}) = RouteEditCameraChangedEvent;

  //endregion Screen

  //region Route
  factory RouteEditEvent.nameChanged(String name) = RouteEditNameChangedEvent;
  factory RouteEditEvent.codeChanged(String code) = RouteEditCodeChangedEvent;
  factory RouteEditEvent.colorPickRequested(Rect rect) = RouteEditColorPickRequestedEvent;
  factory RouteEditEvent.statusChanged(RouteStatusEnum status) = RouteEditStatusChangedEvent;
  factory RouteEditEvent.speedChanged(double speed) = RouteEditSpeedChangedEvent;
  factory RouteEditEvent.deletePressed() = RouteEditDeletePressedEvent;

  //endregion Route

  //region Points
  factory RouteEditEvent.addModeToggled() = RouteEditAddModeToggledEvent;
  factory RouteEditEvent.pointAdded(LatLng point) = RouteEditPointAddedEvent;
  factory RouteEditEvent.pointMoved({required String pointId, required LatLng point}) = RouteEditPointMovedEvent;
  factory RouteEditEvent.pointRenamed({required String pointId, required String name}) = RouteEditPointRenamedEvent;
  factory RouteEditEvent.pointDeleted(String pointId) = RouteEditPointDeletedEvent;
  factory RouteEditEvent.pointReordered({required int index, required int step}) = RouteEditPointReorderedEvent;
  factory RouteEditEvent.pointLatChanged({required String pointId, required double lat}) =
      RouteEditPointLatChangedEvent;
  factory RouteEditEvent.pointLngChanged({required String pointId, required double lng}) =
      RouteEditPointLngChangedEvent;
  factory RouteEditEvent.pointStopChanged({required String pointId, required double stop}) =
      RouteEditPointStopChangedEvent;

  //endregion Points
}

//region Screen
class RouteEditStartedEvent implements RouteEditEvent {
  RouteEditStartedEvent();
}

/// "العودة إلى عرض المسارات"
class RouteEditBackPressedEvent implements RouteEditEvent {
  RouteEditBackPressedEvent();
}

/// The route map moved (kept for the routes screen).
class RouteEditCameraChangedEvent implements RouteEditEvent {
  final LatLng center;
  final double zoom;

  RouteEditCameraChangedEvent({required this.center, required this.zoom});
}

//endregion Screen

//region Route
class RouteEditNameChangedEvent implements RouteEditEvent {
  final String name;

  RouteEditNameChangedEvent(this.name);
}

class RouteEditCodeChangedEvent implements RouteEditEvent {
  final String code;

  RouteEditCodeChangedEvent(this.code);
}

/// The colour field was pressed: open the browser picker over [rect] (page coordinates).
class RouteEditColorPickRequestedEvent implements RouteEditEvent {
  final Rect rect;

  RouteEditColorPickRequestedEvent(this.rect);
}

class RouteEditStatusChangedEvent implements RouteEditEvent {
  final RouteStatusEnum status;

  RouteEditStatusChangedEvent(this.status);
}

class RouteEditSpeedChangedEvent implements RouteEditEvent {
  final double speed;

  RouteEditSpeedChangedEvent(this.speed);
}

/// "حذف المسار"
class RouteEditDeletePressedEvent implements RouteEditEvent {
  RouteEditDeletePressedEvent();
}

//endregion Route

//region Points
/// "إضافة نقطة" / "إنهاء الإضافة"
class RouteEditAddModeToggledEvent implements RouteEditEvent {
  RouteEditAddModeToggledEvent();
}

/// A map click in add mode.
class RouteEditPointAddedEvent implements RouteEditEvent {
  final LatLng point;

  RouteEditPointAddedEvent(this.point);
}

/// A pin drag.
class RouteEditPointMovedEvent implements RouteEditEvent {
  final String pointId;
  final LatLng point;

  RouteEditPointMovedEvent({required this.pointId, required this.point});
}

class RouteEditPointRenamedEvent implements RouteEditEvent {
  final String pointId;
  final String name;

  RouteEditPointRenamedEvent({required this.pointId, required this.name});
}

class RouteEditPointDeletedEvent implements RouteEditEvent {
  final String pointId;

  RouteEditPointDeletedEvent(this.pointId);
}

/// The arrows: +1 = "تحريك لأعلى" (towards the destination), −1 = "تحريك لأسفل".
class RouteEditPointReorderedEvent implements RouteEditEvent {
  final int index;
  final int step;

  RouteEditPointReorderedEvent({required this.index, required this.step});
}

class RouteEditPointLatChangedEvent implements RouteEditEvent {
  final String pointId;
  final double lat;

  RouteEditPointLatChangedEvent({required this.pointId, required this.lat});
}

class RouteEditPointLngChangedEvent implements RouteEditEvent {
  final String pointId;
  final double lng;

  RouteEditPointLngChangedEvent({required this.pointId, required this.lng});
}

class RouteEditPointStopChangedEvent implements RouteEditEvent {
  final String pointId;
  final double stop;

  RouteEditPointStopChangedEvent({required this.pointId, required this.stop});
}

//endregion Points
