import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_color_filters.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';

import 'app_map_overlays_layout.dart';
import 'app_map_pin_layout.dart';
import 'app_map_press_tracker.dart';
import 'app_map_reveal.dart';
import 'app_map_scene.dart';

/// The route map of every route screen (`MapCanvas` of page.tsx): OpenStreetMap tiles in the original
/// muted colors, the route line and its numbered pins, the city label, the zoom tools, the hint, the
/// tile error banner and the attribution.
///
/// * flutter_map only draws: the pointer rules are the original ones ([AppMapPressTracker]), so a
///   click adds a point in [AppMapModeEnum.adding], a pin drag reports [onMove] in the editable modes,
///   and any other drag pans.
/// * The mouse wheel stays with the page and touch drags stay on the map (`touch-action:none`).
/// * The tools and re-centering glide (deviation D1); far moves and reduced motion jump.
class AppMapLayout extends StatefulWidget {
  final AppMapScene scene;
  final AppMapModeEnum mode;

  /// Changing it re-centers the map on the city, like a city change (`[city.id, focus]`).
  final int focus;

  /// The phone preview: no map label and no hint (`.phone-map .map-note, .map-label {display:none}`).
  final bool isPreview;

  /// The `.map` minimum height; the screen can set its own (editor, phone preview).
  final double? minHeight;

  /// Where to start instead of the city at zoom 14, to keep the view across screens.
  final LatLng? initialCenter;
  final double? initialZoom;

  /// The camera to take again when the map comes back on screen (its screen kept alive offstage in between):
  /// the view kept by the other route screen, like the original's single map, or the city at zoom 14 when it
  /// gives none.
  final ({LatLng center, double zoom})? Function()? cameraOnShow;

  final ValueChanged<LatLng>? onAdd;
  final void Function(String pointId, LatLng point)? onMove;
  final void Function(LatLng center, double zoom)? onCameraChanged;

  /// Where the tiles come from: this one, else a [TileProvider] registered in DI (tests), else the
  /// OpenStreetMap server.
  final TileProvider? tileProvider;

  const AppMapLayout({
    super.key,
    required this.scene,
    this.mode = AppMapModeEnum.readOnly,
    this.focus = 0,
    this.isPreview = false,
    this.minHeight,
    this.initialCenter,
    this.initialZoom,
    this.cameraOnShow,
    this.onAdd,
    this.onMove,
    this.onCameraChanged,
    this.tileProvider,
  });

  /// `.map {min-height:450px}`, 500px at ≤1000, 440px at ≤650.
  static double minHeightOf(BuildContext context) {
    if (context.isMobile) return AppDimensions.height440;
    if (context.isTabletDown) return AppDimensions.height500;
    return AppDimensions.height450;
  }

  @override
  State<AppMapLayout> createState() => _AppMapLayoutState();
}

class _AppMapLayoutState extends State<AppMapLayout> with TickerProviderStateMixin {
  final _map = MapController();

  /// flutter_map listens to keys on its own focus node: keep it out of the Tab order (the `.map` div
  /// is not focusable; the tools and the attribution are).
  final _keyboardFocus = FocusNode(debugLabel: 'AppMapLayout', skipTraversal: true, canRequestFocus: false);
  late final AnimationController _glide;

  /// The reveal of the route shown (comet, springing pins, travelling light), null at rest.
  late final AnimationController _revealClock = AnimationController(vsync: this)..addListener(_revealTick);
  AppMapReveal? _reveal;

  /// The tile layer, rebuilt only when the reduced-motion setting changes (its State, and the tiles it
  /// holds, are kept: FR-023 of 005).
  Widget? _tiles;
  bool? _tilesReduceMotion;

  /// The running glide, from the camera at its start to its target.
  LatLng _glideFromCenter = const LatLng(0, 0);
  LatLng _glideToCenter = const LatLng(0, 0);
  double _glideFromZoom = AppConstants.mapZoomDefault;
  double _glideToZoom = AppConstants.mapZoomDefault;

  bool _hasTileError = false;
  AppMapPressTracker? _press;

  /// Set by a pin's own pointer-down, which runs just before the map's.
  String? _pressedPointId;

  /// Whether the map's screen is on screen (null before the first check).
  bool? _isShown;

  /// Set by a press on a tool or the attribution, before the map sees it.
  bool _isControlPressed = false;

  /// The projected camera center when the press started.
  Offset _pressCenter = Offset.zero;

  MapCamera get _camera => _map.camera;

  /// *** region Lifecycle *** ///
  @override
  void initState() {
    super.initState();
    _glide = AnimationController(vsync: this)..addListener(_glideTick);
    // After the first frame: the reduced-motion setting is known then
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startReveal(AppMapScene(cityId: '', cityName: '', cityCenter: widget.scene.cityCenter));
    });
  }

  @override
  void didUpdateWidget(AppMapLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    // `useEffect(() => { C(city); Z(14); }, [city.id, focus])`
    if (oldWidget.scene.cityId != widget.scene.cityId || oldWidget.focus != widget.focus) _centerCity();
    if (oldWidget.scene.points != widget.scene.points) _startReveal(oldWidget.scene);
  }

  @override
  void dispose() {
    _glide.dispose();
    _revealClock.dispose();
    _map.dispose();
    _keyboardFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isShown = TickerMode.valuesOf(context).enabled;
    // After the frame: moving the map rebuilds it
    if (isShown && _isShown == false) WidgetsBinding.instance.addPostFrameCallback((_) => _showKeptCamera());
    _isShown = isShown;
  }

  /// *** endregion Lifecycle *** ///

  @override
  Widget build(BuildContext context) {
    final minHeight = widget.minHeight ?? AppMapLayout.minHeightOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.hasBoundedHeight ? math.max(constraints.maxHeight, minHeight) : minHeight;

        return SizedBox(
          width: constraints.maxWidth,
          height: height,
          child: ClipRect(child: _surface()),
        );
      },
    );
  }

  /// The map and everything drawn on it, in the original's DOM order: tiles, line, label, tools, hint, error
  /// banner, attribution, then the pins (`z-index:3`, above all of them). A press anywhere is a press on the
  /// map, except on the tools and the attribution (`closest('button,a')`).
  Widget _surface() {
    final scene = widget.scene;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _pointerDown,
      onPointerMove: _pointerMove,
      onPointerUp: _pointerUp,
      onPointerCancel: (_) => _press = null,
      // Touch drags on the map never scroll the page; presses on the tools and the attribution stay theirs
      child: RawGestureDetector(
        gestures: {
          _MapPressRecognizer: GestureRecognizerFactoryWithHandlers<_MapPressRecognizer>(
            () => _MapPressRecognizer(isMapPress: () => !_isControlPressed),
            (_) {},
          ),
        },
        child: MouseRegion(
          cursor: widget.mode.cursor,
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.initialCenter ?? scene.cityCenter,
              initialZoom: widget.initialZoom ?? AppConstants.mapZoomDefault,
              minZoom: AppConstants.mapZoomMin,
              maxZoom: AppConstants.mapZoomMax,
              backgroundColor: AppColors.mapBackground,
              // No wheel, drag, pinch or keys: the page keeps the wheel, the pointer is handled above
              interactionOptions: InteractionOptions(
                flags: InteractiveFlag.none,
                keyboardOptions: KeyboardOptions(
                  enableArrowKeysPanning: false,
                  performLeapTriggerDuration: null,
                  autofocus: false,
                  focusNode: _keyboardFocus,
                ),
              ),
              onPositionChanged: (camera, _) => widget.onCameraChanged?.call(camera.center, camera.zoom),
            ),
            children: [
              _tilesFor(context),
              ?_line(scene),
              ?_glows(scene),
              if (!widget.isPreview) AppMapLabelLayout(cityName: scene.cityName),
              _control(
                AppMapToolsLayout(
                  onZoomIn: () => _zoomBy(AppConstants.mapZoomStep),
                  onZoomOut: () => _zoomBy(-AppConstants.mapZoomStep),
                  onCenter: _centerCity,
                ),
              ),
              if (!widget.isPreview) AppMapNoteLayout(text: widget.mode.noteKey.tr),
              // After the tools: it covers them
              if (_hasTileError) const AppMapErrorLayout(),
              _control(
                AppMapAttributionLayout(
                  onPressed: () => Get.find<AppBrowserService>().openInNewTab(AppUrls.mapAttribution),
                ),
              ),
              _pins(scene),
            ],
          ),
        ),
      ),
    );
  }

  /// A button or link on the map ([positioned] in the map stack): a press on it is not a press on the map.
  Widget _control(Widget positioned) {
    return Positioned.fill(
      child: Listener(
        behavior: HitTestBehavior.deferToChild,
        onPointerDown: (_) => _isControlPressed = true,
        child: Stack(children: [positioned]),
      ),
    );
  }

  /// `.route-svg`: a white 9px casing under the 5px route color, round joins and flat ends.
  Widget? _line(AppMapScene scene) {
    final color = scene.color;
    if (color == null || scene.points.length < 2) return null;

    final drawn = _reveal?.drawnLine(_revealTime);
    final points = drawn ?? [for (final point in scene.points) point.point];
    if (points.length < 2) return null;
    return PolylineLayer(
      simplificationTolerance: 0,
      polylines: [
        Polyline(
          points: points,
          color: AppColors.white,
          strokeWidth: AppDimensions.width9,
          strokeCap: StrokeCap.butt,
          strokeJoin: StrokeJoin.round,
        ),
        Polyline(
          points: points,
          color: color,
          strokeWidth: AppDimensions.width5,
          strokeCap: StrokeCap.butt,
          strokeJoin: StrokeJoin.round,
        ),
      ],
    );
  }

  /// `.pin`: numbered from 1 for the origin; the first and the last carry their name.
  Widget _pins(AppMapScene scene) {
    final color = scene.color ?? AppColors.brand;
    final last = scene.points.length - 1;

    return MarkerLayer(
      markers: [
        for (var i = 0; i < scene.points.length; i++)
          Marker(
            key: ValueKey(scene.points[i].id),
            point: scene.points[i].point,
            width: AppMapPinLayout.size,
            height: AppMapPinLayout.size,
            // Springs in when the comet reaches it, then rests at its size (deviation D2)
            child: AppMapPinEntranceLayout(
              scale: _reveal?.pinScale(i, _revealTime) ?? AppConstants.scaleFull,
              child: AppMapPinLayout(
                number: i + 1,
                color: color,
                label: i == 0 || i == last ? scene.points[i].name : null,
                tooltip: widget.mode.canMovePins
                    ? AppStrings.pinDragHint.trParams({'name': scene.points[i].name})
                    : scene.points[i].name,
                onPressed: () => _pressedPointId = scene.points[i].id,
              ),
            ),
          ),
      ],
    );
  }

  /// The comet drawing the line, then the light riding it, while the route is revealed.
  Widget? _glows(AppMapScene scene) {
    final glows = _reveal?.glows(_revealTime) ?? const [];
    if (glows.isEmpty) return null;
    final color = scene.color ?? AppColors.brand;

    return IgnorePointer(
      child: MarkerLayer(
        markers: [
          for (final glow in glows)
            Marker(
              point: glow.point,
              width: AppMapGlowLayout.size,
              height: AppMapGlowLayout.size,
              child: AppMapGlowLayout(color: color, glow: glow),
            ),
        ],
      ),
    );
  }

  /// region Reveal
  double get _revealTime => _revealClock.value * (_revealClock.duration?.inMilliseconds ?? 0);

  /// Reveals the route shown when it is another one than [before]'s (not an edit of it).
  void _startReveal(AppMapScene before) {
    final scene = widget.scene;
    if (context.reduceMotion || !AppMapReveal.isNewRoute(before, scene)) return;

    final reveal = AppMapReveal(scene.points);
    _reveal = reveal;
    _revealClock
      ..duration = reveal.duration
      ..forward(from: 0);
  }

  void _revealTick() {
    if (_revealClock.isCompleted) _reveal = null;
    setState(() {});
  }

  /// endregion Reveal

  /// region Pointer
  void _pointerDown(PointerDownEvent event) {
    final pointId = _pressedPointId;
    _pressedPointId = null;
    if (_isControlPressed) {
      _isControlPressed = false;
      return;
    }
    if (event.kind == PointerDeviceKind.mouse && event.buttons != kPrimaryButton) return;

    _stopGlide();
    _pressCenter = _camera.projectAtZoom(_camera.center);
    _press = AppMapPressTracker.down(mode: widget.mode, start: event.localPosition, pointId: pointId);
  }

  void _pointerMove(PointerMoveEvent event) {
    final press = _press;
    if (press == null) return;

    final position = event.localPosition;
    switch (press.move(position)) {
      case AppMapPressMovePin(:final pointId):
        widget.onMove?.call(pointId, _camera.screenOffsetToLatLng(position));
      case AppMapPressPan(:final delta):
        _map.move(_camera.unprojectAtZoom(_pressCenter - delta), _camera.zoom);
      case AppMapPressNone():
        break;
    }
  }

  void _pointerUp(PointerUpEvent event) {
    final press = _press;
    _press = null;
    if (press != null && press.up()) widget.onAdd?.call(_camera.screenOffsetToLatLng(event.localPosition));
  }

  /// endregion Pointer

  /// region Camera
  /// "توسيط المدينة", a city change or a focus change: the city center at zoom 14.
  void _centerCity() => _moveCamera(widget.scene.cityCenter, AppConstants.mapZoomDefault);

  /// The zoom tools: one step from where the camera is going, between 5 and 18.
  void _zoomBy(double step) {
    final isGliding = _glide.isAnimating;
    final center = isGliding ? _glideToCenter : _camera.center;
    final zoom = isGliding ? _glideToZoom : _camera.zoom;
    _moveCamera(center, zoom + step);
  }

  void _moveCamera(LatLng center, double zoom) {
    final target = zoom.clamp(AppConstants.mapZoomMin, AppConstants.mapZoomMax).toDouble();
    final duration = context.motion(AppConstants.mapCameraDuration);
    final camera = _camera;
    _stopGlide();

    // Farther than a couple of map sizes, a glide would stream hundreds of tiles: jump instead
    final distance = (camera.projectAtZoom(center) - camera.projectAtZoom(camera.center)).distance;
    final size = camera.nonRotatedSize;
    final isFar = distance > AppConstants.mapFarJumpViewports * math.max(size.width, size.height);
    if (duration == Duration.zero || isFar) {
      _map.move(center, target);
      return;
    }

    _glideFromCenter = camera.center;
    _glideFromZoom = camera.zoom;
    _glideToCenter = center;
    _glideToZoom = target;
    _glide
      ..duration = duration
      ..forward(from: 0);
  }

  void _glideTick() {
    final t = Curves.easeInOutCubic.transform(_glide.value);
    if (t >= 1) {
      _map.move(_glideToCenter, _glideToZoom);
      return;
    }

    final latitude = _lerp(_glideFromCenter.latitude, _glideToCenter.latitude, t);
    final longitude = _lerp(_glideFromCenter.longitude, _glideToCenter.longitude, t);
    _map.move(LatLng(latitude, longitude), _lerp(_glideFromZoom, _glideToZoom, t));
  }

  void _stopGlide() {
    if (_glide.isAnimating) _glide.stop();
  }

  static double _lerp(double from, double to, double t) => from + (to - from) * t;

  /// endregion Camera

  /// Scene changes redraw the line and pins, never the tiles. With reduced motion the tiles show at once
  /// instead of fading in (009 FR-013).
  Widget _tilesFor(BuildContext context) {
    final reduceMotion = context.reduceMotion;
    if (_tiles != null && _tilesReduceMotion == reduceMotion) return _tiles!;
    _tilesReduceMotion = reduceMotion;
    return _tiles = ColorFiltered(
      colorFilter: AppColorFilters.tiles,
      child: TileLayer(
        urlTemplate: AppUrls.mapTiles,
        userAgentPackageName: AppConstants.mapPackageName,
        tileProvider:
            widget.tileProvider ??
            (Get.isRegistered<TileProvider>() ? Get.find<TileProvider>() : NetworkTileProvider()),
        tileDisplay: reduceMotion ? const TileDisplay.instantaneous() : const TileDisplay.fadeIn(),
        // A failed tile is dropped as soon as it leaves the view, so it is requested again when its view comes back
        evictErrorTileStrategy: EvictErrorTileStrategy.notVisible,
        errorTileCallback: (tile, error, stackTrace) => _tileFailed(),
      ),
    );
  }

  /// Back on screen: the view the other route screen kept, at once; with none kept (another screen in
  /// between, where the original unmounts its map), the city at zoom 14.
  void _showKeptCamera() {
    final cameraOnShow = widget.cameraOnShow;
    if (!mounted || cameraOnShow == null) return;
    final camera = cameraOnShow() ?? (center: widget.scene.cityCenter, zoom: AppConstants.mapZoomDefault);
    _stopGlide();
    _map.move(camera.center, camera.zoom);
  }

  /// `<img onError={() => F(true)}>`: once a tile fails, the banner stays.
  void _tileFailed() {
    if (_hasTileError || !mounted) return;
    setState(() => _hasTileError = true);
  }
}

/// Claims every press on the map at once (an [EagerGestureRecognizer]), except one that started on a tool
/// or the attribution, so their own taps still win.
class _MapPressRecognizer extends EagerGestureRecognizer {
  final bool Function() isMapPress;

  _MapPressRecognizer({required this.isMapPress});

  @override
  bool isPointerAllowed(PointerDownEvent event) => isMapPress() && super.isPointerAllowed(event);
}
