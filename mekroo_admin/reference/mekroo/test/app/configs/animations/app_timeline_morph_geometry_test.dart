import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo/app/configs/animations/app_timeline_morph_geometry.dart';

void main() {
  const metrics = AppTimelineMorphMetrics(
    collapsedNodeSize: 24,
    expandedNodeSize: 32,
    titleHeight: 20,
    stripGap: 8,
    gap: 10,
    rowGap: 16,
    detailsGap: 2,
  );

  /// A walk (no details) then two rides whose details wrap on one and two lines.
  AppTimelineMorphGeometry geometry([TextDirection textDirection = TextDirection.ltr]) {
    return AppTimelineMorphGeometry(
      width: 300,
      rows: const [
        AppTimelineMorphRow(trailingWidth: 60),
        AppTimelineMorphRow(trailingWidth: 80, detailsHeight: 30),
        AppTimelineMorphRow(trailingWidth: 80, detailsHeight: 45),
      ],
      metrics: metrics,
      textDirection: textDirection,
    );
  }

  test('collapsed: stops share the width on one row, titles centered under their node', () {
    final strip = geometry();

    expect(strip.node(0, 0).center, const Offset(50, 12));
    expect(strip.node(1, 0).center, const Offset(150, 12));
    expect(strip.node(2, 0).center, const Offset(250, 12));
    expect(strip.title(1, 0), const Rect.fromLTWH(100, 32, 100, 20));
    expect(strip.height(0), 24 + 8 + 20);
  });

  test('expanded: title beside the node, trailing at the end of the row, details under the title', () {
    final list = geometry();

    // Row without details: as tall as its node.
    expect(list.node(0, 1), const Rect.fromLTWH(0, 0, 32, 32));
    expect(list.row(0), const Rect.fromLTWH(0, 0, 300, 32));

    // Next row starts after the gap; the title leaves room for the trailing text.
    expect(list.node(1, 1), const Rect.fromLTWH(0, 48, 32, 32));
    expect(list.title(1, 1), const Rect.fromLTWH(42, 54, 300 - 42 - 90, 20));
    expect(list.trailing(1, 1), const Rect.fromLTWH(220, 54, 80, 20));
    expect(list.details(1, 1), const Rect.fromLTWH(42, 76, 258, 30));
    expect(list.row(1), const Rect.fromLTWH(0, 48, 300, 58));

    // Last row grows with its two lines of details.
    expect(list.node(2, 1).top, 48 + 58 + 16);
    expect(list.height(1), 122 + 6 + 20 + 2 + 45);
  });

  test('in between, rects and height are straight lerps so a drag tracks the finger', () {
    final morph = geometry();

    expect(morph.height(0.5), (morph.height(0) + morph.height(1)) / 2);
    expect(morph.node(2, 0.5), Rect.lerp(morph.node(2, 0), morph.node(2, 1), 0.5));
    expect(morph.title(1, 0.25), Rect.lerp(morph.title(1, 0), morph.title(1, 1), 0.25));
  });

  test('trailing and details travel together with their node', () {
    final morph = geometry();
    final nodeTravel = morph.node(1, 0.3).topLeft - morph.node(1, 1).topLeft;

    expect(morph.details(1, 0.3).topLeft, morph.details(1, 1).topLeft + nodeTravel);
    expect(morph.trailing(1, 0.3).topLeft, morph.trailing(1, 1).topLeft + nodeTravel);
  });

  test('RTL mirrors every rect: the list starts at the right edge, trailing on the left', () {
    final ltr = geometry();
    final rtl = geometry(TextDirection.rtl);

    for (final progress in [0.0, 0.4, 1.0]) {
      for (var index = 0; index < 3; index++) {
        for (final (mirrored, original) in [
          (rtl.node(index, progress), ltr.node(index, progress)),
          (rtl.title(index, progress), ltr.title(index, progress)),
          (rtl.trailing(index, progress), ltr.trailing(index, progress)),
          (rtl.details(index, progress), ltr.details(index, progress)),
        ]) {
          expect(mirrored.left, closeTo(300 - original.right, 1e-9));
          expect(mirrored.top, original.top);
        }
      }
    }
    expect(rtl.node(0, 1).right, 300);
    expect(rtl.trailing(1, 1).left, 0);
    expect(rtl.node(0, 0).center.dx, 250, reason: 'The first stop reads first, on the right');
  });
}
