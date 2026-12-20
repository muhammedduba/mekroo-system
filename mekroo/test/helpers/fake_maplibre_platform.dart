import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl_platform_interface/maplibre_gl_platform_interface.dart';

/// Stands in for the native MapLibre view in widget tests (no platform views there).
///
/// The map is "created" and its style "loaded" right after the first frame;
/// every other platform call succeeds and does nothing. The camera stays
/// where it was created, or where the last [animateCamera] sent it.
class FakeMapLibrePlatform extends MapLibrePlatform {
  CameraPosition? _camera;

  /// Makes every `MapLibreMap` built from now on use a fake, until the test ends.
  static void install() {
    final original = MapLibrePlatform.createInstance;
    MapLibrePlatform.createInstance = FakeMapLibrePlatform.new;
    addTearDown(() => MapLibrePlatform.createInstance = original);
  }

  @override
  Widget buildView(
    Map<String, dynamic> creationParams,
    OnPlatformViewCreatedCallback onPlatformViewCreated,
    Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers,
  ) {
    final initial = creationParams['initialCameraPosition'];
    _camera = initial == null ? null : CameraPosition.fromMap(initial);

    WidgetsBinding.instance.addPostFrameCallback((_) => onPlatformViewCreated(0));
    return const SizedBox.expand();
  }

  @override
  Future<void> initPlatform(int id) async {
    WidgetsBinding.instance.addPostFrameCallback((_) => onMapStyleLoadedPlatform(null));
  }

  @override
  Future<CameraPosition?> updateMapOptions(Map<String, dynamic> optionsUpdate) async => _camera;

  @override
  Future<bool?> animateCamera(CameraUpdate cameraUpdate, {Duration? duration}) async {
    final update = cameraUpdate.toJson() as List<dynamic>;
    if (update.first == 'newLatLngZoom') {
      final target = update[1] as List<dynamic>;
      _camera = CameraPosition(
        target: LatLng(target[0] as double, target[1] as double),
        zoom: update[2] as double,
      );
    }
    return true;
  }

  @override
  Future<CameraPosition?> queryCameraPosition() async => _camera;

  /// Sources, layers, images, dispose...: accepted and ignored.
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
