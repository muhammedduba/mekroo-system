import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_equal_height_row_layout.dart';

const _first = Key('first');
const _second = Key('second');

Future<void> pumpRow(
  WidgetTester tester, {
  required TextDirection direction,
  Widget? secondChild,
  List<AppGridTrack> tracks = const [AppGridTrack.fr(13), AppGridTrack.fr(10)],
  double minHeight = 0,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 250,
          child: AppEqualHeightRowLayout(
            tracks: tracks,
            minHeight: minHeight,
            gap: 20,
            children: [
              const SizedBox(key: _first, height: 100),
              secondChild ?? const SizedBox(key: _second, height: 40),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('splits the width 13:10 after the gap and stretches both to the tallest child', (tester) async {
    await pumpRow(tester, direction: TextDirection.ltr);

    expect(tester.getSize(find.byKey(_first)), const Size(130, 100));
    expect(tester.getSize(find.byKey(_second)), const Size(100, 100));
    expect(tester.getTopLeft(find.byKey(_first)).dx, 0);
    expect(tester.getTopLeft(find.byKey(_second)).dx, 150);
  });

  testWidgets('in RTL the first child sits on the right', (tester) async {
    await pumpRow(tester, direction: TextDirection.rtl);

    expect(tester.getTopRight(find.byKey(_first)).dx, 250);
    expect(tester.getTopLeft(find.byKey(_second)).dx, 0);
  });

  testWidgets('a child holding a scroll view lays out without intrinsic errors', (tester) async {
    await pumpRow(
      tester,
      direction: TextDirection.rtl,
      secondChild: ConstrainedBox(
        key: _second,
        constraints: const BoxConstraints(maxHeight: 60),
        child: SingleChildScrollView(child: Column(children: List.generate(10, (_) => const SizedBox(height: 30)))),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(_first)).height, 100);
    expect(tester.getSize(find.byKey(_second)).height, 100);
  });

  testWidgets('fixed tracks keep their width and the fraction takes the rest', (tester) async {
    await pumpRow(tester, direction: TextDirection.rtl, tracks: const [AppGridTrack.fixed(60), AppGridTrack.fr(1)]);

    expect(tester.getSize(find.byKey(_first)).width, 60);
    expect(tester.getSize(find.byKey(_second)).width, 250 - 60 - 20);
    expect(tester.getTopRight(find.byKey(_first)).dx, 250);
  });

  testWidgets('a fraction never goes under its minimum (minmax)', (tester) async {
    await pumpRow(
      tester,
      direction: TextDirection.ltr,
      tracks: const [AppGridTrack.fixed(200), AppGridTrack.fr(1, min: 120)],
    );

    expect(tester.getSize(find.byKey(_second)).width, 120);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the row stretches to its minimum height', (tester) async {
    await pumpRow(tester, direction: TextDirection.ltr, minHeight: 300);

    expect(tester.getSize(find.byKey(_first)).height, 300);
    expect(tester.getSize(find.byKey(_second)).height, 300);
  });
}
