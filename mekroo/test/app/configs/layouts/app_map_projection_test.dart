import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_map_region.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_projection.dart';

void main() {
  const aleppo = LatLng(36.2021, 37.1343);
  const damascus = LatLng(33.5138, 36.2765);

  /// Screen position of [point] for a camera, in a [viewport].
  Offset onScreen(LatLng point, AppMapCamera camera, Size viewport) {
    return AppMapProjection.project(point, camera.zoom) -
        AppMapProjection.project(camera.center, camera.zoom) +
        viewport.center(Offset.zero);
  }

  test('project and unproject are inverse', () {
    for (final zoom in [0.0, 7.5, 16.0]) {
      final back = AppMapProjection.unproject(AppMapProjection.project(aleppo, zoom), zoom);
      expect(back.latitude, closeTo(aleppo.latitude, 1e-9));
      expect(back.longitude, closeTo(aleppo.longitude, 1e-9));
    }
  });

  test('fit keeps every point inside the viewport, clear of the padding, as close as possible', () {
    const viewport = Size(360, 800);
    const padding = EdgeInsets.fromLTRB(40, 150, 40, 300);
    final camera = AppMapProjection.fit(const [aleppo, damascus], viewport, padding: padding);

    final free = padding.deflateRect(Offset.zero & viewport);
    final a = onScreen(aleppo, camera, viewport);
    final b = onScreen(damascus, camera, viewport);

    for (final point in [a, b]) {
      expect(point.dx, inInclusiveRange(free.left - 1e-6, free.right + 1e-6));
      expect(point.dy, inInclusiveRange(free.top - 1e-6, free.bottom + 1e-6));
    }
    // Tight: the points span the free space on one axis.
    final spansWidth = ((a.dx - b.dx).abs() - free.width).abs() < 1e-6;
    final spansHeight = ((a.dy - b.dy).abs() - free.height).abs() < 1e-6;
    expect(spansWidth || spansHeight, isTrue);
  });

  test('fit never zooms closer than maxZoom (a single point, or very close points)', () {
    final camera = AppMapProjection.fit(const [aleppo], const Size(360, 800), maxZoom: 16);

    expect(camera.zoom, 16);
    expect(camera.center.latitude, closeTo(aleppo.latitude, 1e-9));
  });

  test('the lowest zoom shows the whole of Syria, not more', () {
    const viewport = Size(360, 800);
    final zoom = AppMapRegion.fitZoom(viewport);
    final span = AppMapProjection.project(
          LatLng(AppMapRegion.southWest.latitude, AppMapRegion.northEast.longitude),
          zoom,
        ) -
        AppMapProjection.project(
          LatLng(AppMapRegion.northEast.latitude, AppMapRegion.southWest.longitude),
          zoom,
        );

    expect(span.dx, lessThanOrEqualTo(viewport.width + 1e-6));
    expect(span.dy, lessThanOrEqualTo(viewport.height + 1e-6));
    expect(math.max(span.dx / viewport.width, span.dy / viewport.height), closeTo(1, 1e-6));
  });

  test('the region knows what is in Syria', () {
    expect(AppMapRegion.contains(aleppo), isTrue);
    expect(AppMapRegion.contains(const LatLng(48.8566, 2.3522)), isFalse);
  });
}
