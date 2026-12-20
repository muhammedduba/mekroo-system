import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_auto_table_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_fr_grid_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_inline_flow_layout.dart';

/// Words of a text: each a box that wraps like a word.
Widget _words(List<double> widths, double height, {Key? key}) {
  return AppInlineFlowLayout(
    key: key,
    children: [
      for (final width in widths)
        AppInlineFlowItem(
          breakable: true,
          child: SizedBox(width: width, height: height),
        ),
    ],
  );
}

/// The cities table rebuilt with boxes of the sizes Chrome measured (see contracts/cities-settings-ui.md).
List<Widget> _header() => [
  _words([36.44], 13),
  _words([45.14, 21.5], 13, key: const Key('th1')),
  _words([50], 13),
  _words([25], 13),
];

/// "خط العرض" (53px, longest word 33.23) or "خط الطول" (50.625px, longest word 30.86), then the field.
Widget _label(String id, {required double word, required double rest}) {
  return AppInlineFlowLayout(
    children: [
      AppInlineFlowItem(breakable: true, baseline: 11, child: SizedBox(width: word, height: 14)),
      AppInlineFlowItem(breakable: true, baseline: 11, child: SizedBox(width: rest, height: 14)),
      AppInlineFlowItem(
        fillCap: 180,
        defaultWidth: 159,
        baseline: 30,
        child: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: SizedBox(key: Key(id), height: 38),
        ),
      ),
    ],
  );
}

AppTableRow _row(String id, {double button = 124.59, double buttonHeight = 38}) {
  return AppTableRow(
    key: ValueKey(id),
    cells: [
      AppInlineFlowLayout(
        children: [
          AppInlineFlowItem(fillCap: 180, defaultWidth: 184, child: SizedBox(key: Key('name-$id'), height: 40)),
        ],
      ),
      SizedBox(key: Key('count-$id'), width: 7.61, height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: AppFrGridLayout(
          gap: 10,
          children: [_label('lat-$id', word: 33.23, rest: 19.77), _label('lng-$id', word: 30.86, rest: 19.765)],
        ),
      ),
      AppInlineFlowLayout(
        children: [
          AppInlineFlowItem(
            endMargin: 10,
            baseline: 23,
            child: SizedBox(key: Key('view-$id'), width: button, height: buttonHeight),
          ),
          AppInlineFlowItem(baseline: 21, child: SizedBox(key: Key('trash-$id'), width: 26, height: 26)),
        ],
      ),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  List<String> rows = const ['aleppo', 'damascus'],
  double button = 124.59,
  double buttonHeight = 38,
  bool disableAnimations = false,
}) {
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Align(
          alignment: Alignment.topRight,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: AppAutoTableLayout(
              width: width,
              header: _header(),
              rows: [for (final id in rows) _row(id, button: button, buttonHeight: buttonHeight)],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  Rect table(WidgetTester tester) => tester.getRect(find.byType(AppAutoTableLayout));

  /// [key]'s rectangle from the table's top-right corner: (distance from the right, top, width, height).
  ({double rOff, double top, double width, double height}) at(WidgetTester tester, String key) {
    final rect = tester.getRect(find.byKey(Key(key)));
    final origin = table(tester);
    return (rOff: origin.right - rect.right, top: rect.top - origin.top, width: rect.width, height: rect.height);
  }

  group('AppAutoTableLayout geometry (the cities table)', () {
    testWidgets('1550: widest widths shared in proportion; one-line header and fields', (tester) async {
      await _pump(tester, width: 1201);
      await tester.pumpAndSettle();

      expect(table(tester).size, const Size(1201, 248), reason: 'header 43.5 + 2 × 102 + 0.5');
      // Column starts, from the right: 25 + the widths 262.38 / 120.73 / 579.73 / 238.16, minus the 25 padding
      final name = at(tester, 'name-aleppo');
      expect(name.rOff, closeTo(15, 0.05));
      expect(name.width, 180);
      expect(name.top, closeTo(161.5 - 130.5 + 43.5, 0.05), reason: 'centred in the 65px content');

      final count = at(tester, 'count-aleppo');
      expect(count.rOff, closeTo(262.38 + 15, 0.1));
      expect(count.top, closeTo(43.5 + 43, 0.05));

      final lat = at(tester, 'lat-aleppo');
      expect(lat.rOff, closeTo(476.11 - 25, 0.1), reason: 'next to its 53px label text');
      expect(lat.top, closeTo(43.5 + 35.5, 0.05));

      final view = at(tester, 'view-aleppo');
      expect(view.rOff, closeTo(1002.84 - 25, 0.1));
      expect(view.top, closeTo(43.5 + 32, 0.05));
      final trash = at(tester, 'trash-aleppo');
      expect(trash.rOff, closeTo(1137.44 - 25, 0.1));
      expect(trash.top, closeTo(43.5 + 34, 0.05), reason: 'on the button baseline');

      expect(at(tester, 'name-damascus').top, closeTo(name.top + 102, 0.05));
    });

    testWidgets('1200: shared between the narrowest and widest; header wraps, fields and icon drop', (tester) async {
      await _pump(tester, width: 914, button: 110, buttonHeight: 36);
      await tester.pumpAndSettle();

      expect(table(tester).size, const Size(914, 289), reason: 'header 56.5 + 2 × 116 + 0.5');
      expect(tester.getSize(find.byKey(const Key('th1'))).height, 26, reason: '"عدد المسارات" on two lines');

      final name = at(tester, 'name-aleppo');
      expect(name.width, closeTo(171.48, 0.05));
      expect(name.top, closeTo(56.5 + 38, 0.05));

      final lat = at(tester, 'lat-aleppo');
      expect(lat.rOff, closeTo(336.84 - 25, 0.1));
      expect(lat.top, closeTo(56.5 + 49.5, 0.05), reason: 'under its label text');

      final view = at(tester, 'view-aleppo');
      final trash = at(tester, 'trash-aleppo');
      expect(view.top, closeTo(56.5 + 27, 0.05));
      expect(trash.rOff, closeTo(view.rOff, 0.001), reason: 'under the button, on the right');
      expect(trash.top, closeTo(view.top + 36, 0.05));
    });

    testWidgets('360: the narrowest widths, wider than the panel', (tester) async {
      await _pump(tester, width: 289, button: 110, buttonHeight: 36);
      await tester.pumpAndSettle();

      expect(table(tester).width, closeTo(395.67, 0.01));
      expect(table(tester).height, closeTo(56.5 + 2 * 130 + 0.5, 0.01));
      expect(at(tester, 'name-aleppo').width, closeTo(36.44, 0.01));
      expect(at(tester, 'lat-aleppo').width, closeTo(33.23, 0.01));
      expect(at(tester, 'lng-aleppo').width, closeTo(30.86, 0.01));
    });

    testWidgets('intrinsic widths of the table: the columns added up', (tester) async {
      await _pump(tester, width: 1201);
      final box = tester.renderObject<RenderBox>(find.byType(AppAutoTableLayout));

      expect(box.getMinIntrinsicWidth(double.infinity), closeTo(66.44 + 75.14 + 104.09 + 164.59, 0.01));
      expect(box.getMaxIntrinsicWidth(double.infinity), closeTo(210 + 96.64 + 464 + 190.59, 0.01));
      await tester.pumpAndSettle();
    });
  });

  group('AppAutoTableLayout motion', () {
    testWidgets('the first rows stagger in', (tester) async {
      await _pump(tester, width: 1201);
      await tester.pump(const Duration(milliseconds: 50));
      final early =
          tester.widgetList<Opacity>(find.byType(Opacity)).length +
          tester.widgetList<FadeTransition>(find.byType(FadeTransition)).length;
      expect(early, greaterThan(0), reason: 'cells are fading in');

      await tester.pumpAndSettle();
      expect(table(tester).height, 248);
    });

    testWidgets('a new row grows in, a removed row shrinks out and leaves', (tester) async {
      await _pump(tester, width: 1201);
      await tester.pumpAndSettle();

      await _pump(tester, width: 1201, rows: ['aleppo', 'damascus', 'homs']);
      await tester.pump(const Duration(milliseconds: 100));
      final growing = table(tester).height;
      expect(growing, greaterThan(248));
      expect(growing, lessThan(350));
      await tester.pumpAndSettle();
      expect(table(tester).height, 350);
      expect(find.byKey(const Key('name-homs')), findsOneWidget);

      await _pump(tester, width: 1201, rows: ['aleppo', 'homs']);
      await tester.pump(const Duration(milliseconds: 100));
      expect(table(tester).height, inExclusiveRange(248, 350));
      expect(find.byKey(const Key('name-damascus')), findsOneWidget, reason: 'kept while it leaves');
      expect(at(tester, 'name-homs').top, greaterThan(at(tester, 'name-damascus').top), reason: 'in its place');
      await tester.pumpAndSettle();
      expect(table(tester).height, 248);
      expect(find.byKey(const Key('name-damascus')), findsNothing);
    });

    testWidgets('reduced motion: rows appear and leave at once', (tester) async {
      await _pump(tester, width: 1201, disableAnimations: true);
      await tester.pumpAndSettle();

      await _pump(tester, width: 1201, rows: ['aleppo'], disableAnimations: true);
      await tester.pump();
      expect(table(tester).height, 146);
      expect(find.byKey(const Key('name-damascus')), findsNothing);
    });

    testWidgets('rows keep their state when a row before them leaves', (tester) async {
      Widget field(String id) => SizedBox(width: 120, child: TextField(key: Key('field-$id')));
      Future<void> pumpRows(List<String> ids) {
        return tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: AppAutoTableLayout(
                  width: 600,
                  header: const [Text('المدينة')],
                  rows: [
                    for (final id in ids) AppTableRow(key: ValueKey(id), cells: [field(id)]),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      await pumpRows(['a', 'b']);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('field-b')), 'حمص');

      await pumpRows(['b']);
      await tester.pumpAndSettle();
      expect(find.text('حمص'), findsOneWidget);
    });
  });

  testWidgets('assistive technology reads a table of rows, column headers and cells', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: AppAutoTableLayout(
              width: 600,
              header: [Text('المدينة'), Text('عدد المسارات')],
              rows: [
                AppTableRow(key: ValueKey('a'), cells: [Text('حلب'), Text('2')]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final header = tester.getSemantics(find.text('المدينة'));
    expect(header.role, SemanticsRole.columnHeader);
    expect(header.parent!.role, SemanticsRole.row);
    expect(header.parent!.parent!.role, SemanticsRole.table);
    expect(tester.getSemantics(find.text('حلب')).role, SemanticsRole.cell);
    semantics.dispose();
  });
}
