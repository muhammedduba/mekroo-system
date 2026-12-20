import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_flex_shrink_row_layout.dart';

/// CSS `flex-shrink:1` cases, checked against the browser (the brand and workspace rows at 1200).
void main() {
  Future<List<Rect>> layOut(WidgetTester tester, double width, List<Widget> children, {double gap = 0}) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: AppFlexShrinkRowLayout(gap: gap, children: children),
          ),
        ),
      ),
    );
    return [
      for (final key in [const Key('a'), const Key('b')]) tester.getRect(find.byKey(key)),
    ];
  }

  testWidgets('an item at its minimum is frozen; the other takes the whole overflow (brand at 1200)', (tester) async {
    final rects = await layOut(tester, 132, gap: 13, const [
      AppFlexShrinkItem(basis: 42, minWidth: 27, child: SizedBox(key: Key('a'), height: 48)),
      AppFlexShrinkItem(basis: 84.2, minWidth: 84.2, child: SizedBox(key: Key('b'), height: 20)),
    ]);
    expect(rects[0].width, closeTo(34.8, 0.01));
    expect(rects[1].width, closeTo(84.2, 0.01));
    // Right to left, centered vertically
    expect(rects[0].right, 132);
    expect(rects[1].right, closeTo(132 - 34.8 - 13, 0.01));
    expect(rects[1].top, 14);
  });

  testWidgets('the overflow is shared in proportion to the bases', (tester) async {
    final rects = await layOut(tester, 120, const [
      AppFlexShrinkItem(basis: 30, minWidth: 0, child: SizedBox(key: Key('a'), height: 10)),
      AppFlexShrinkItem(basis: 100, minWidth: 0, child: SizedBox(key: Key('b'), height: 10)),
    ]);
    expect(rects[0].width, closeTo(30 - 10 * 30 / 130, 0.01));
    expect(rects[1].width, closeTo(100 - 10 * 100 / 130, 0.01));
  });

  testWidgets('a row that fits keeps every basis and leaves the end empty', (tester) async {
    final rects = await layOut(tester, 300, gap: 9, const [
      AppFlexShrinkItem(basis: 30, child: SizedBox(key: Key('a'), height: 10)),
      AppFlexShrinkItem(basis: 100, child: SizedBox(key: Key('b'), height: 10)),
    ]);
    expect(rects[0].width, 30);
    expect(rects[1].width, 100);
    expect(rects[1].left, 300 - 30 - 9 - 100);
  });

  testWidgets('without an item, a text gives its widest content as basis and its longest word as minimum', (
    tester,
  ) async {
    const style = TextStyle(fontSize: 10, fontFamily: 'Ahem');
    final rects = await layOut(tester, 60, const [
      AppFlexShrinkItem(basis: 30, minWidth: 30, child: SizedBox(key: Key('a'), height: 10)),
      // 3 words of 4 letters: 140 wide on one line, 40 at least
      Text('aaaa bbbb cccc', key: Key('b'), style: style),
    ]);
    expect(rects[0].width, 30);
    expect(rects[1].width, 40, reason: 'frozen at its longest word');
  });
}
