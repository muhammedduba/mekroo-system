import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_fr_grid_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_inline_flow_layout.dart';

const _a = Key('a');
const _b = Key('b');
const _c = Key('c');

/// [child] at [width] in an RTL page, top-right corner at the origin of the host.
Future<void> _pump(WidgetTester tester, Widget child, {double? width, TextDirection direction = TextDirection.rtl}) {
  return tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

/// The label of a coordinate field: a 53px text with its baseline at 11, then a 38px field 7px lower whose text
/// baseline is 12 + 11 from its top.
Widget _label() {
  return AppInlineFlowLayout(
    children: [
      const AppInlineFlowItem(breakable: true, baseline: 11, child: SizedBox(key: _a, width: 53, height: 14)),
      AppInlineFlowItem(
        fillCap: 180,
        defaultWidth: 159,
        baseline: 7 + 12 + 11,
        child: const SizedBox(key: _b, height: 45),
      ),
    ],
  );
}

/// The manage cell: a 124.59 × 38 button (baseline 23) with a 10px margin, then a 26px icon button (baseline 21).
Widget _manage() {
  return const AppInlineFlowLayout(
    children: [
      AppInlineFlowItem(endMargin: 10, baseline: 23, child: SizedBox(key: _a, width: 124.59, height: 38)),
      AppInlineFlowItem(baseline: 21, child: SizedBox(key: _b, width: 26, height: 26)),
    ],
  );
}

void main() {
  Rect rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

  group('AppInlineFlowLayout', () {
    testWidgets('a field next to its label text when both fit, baselines aligned (1550)', (tester) async {
      await _pump(tester, _label(), width: 269.86);

      expect(rect(tester, _a), const Rect.fromLTWH(269.86 - 53, 19, 53, 14), reason: 'text on the field line');
      expect(rect(tester, _b).left, closeTo(269.86 - 53 - 180, 0.001));
      expect(rect(tester, _b).width, 180, reason: 'width:100% capped at 180');
      expect(rect(tester, _b).top, 0);
      expect(tester.getSize(find.byType(AppInlineFlowLayout)).height, 45);
    });

    testWidgets('the field drops under the text when the line is too short (1200)', (tester) async {
      await _pump(tester, _label(), width: 201.33);

      expect(rect(tester, _a).topRight, const Offset(201.33, 0));
      expect(rect(tester, _b), const Rect.fromLTWH(201.33 - 180, 14, 180, 45));
      expect(tester.getSize(find.byType(AppInlineFlowLayout)).height, 59);
    });

    testWidgets('a narrow label: the field takes the whole width', (tester) async {
      await _pump(tester, _label(), width: 91.92);

      expect(rect(tester, _b).width, closeTo(91.92, 0.001));
      expect(rect(tester, _b).left, 0);
    });

    testWidgets('intrinsic widths: a field adds nothing to the narrowest and its own width to the widest', (
      tester,
    ) async {
      await _pump(tester, _label(), width: 300);
      final flow = tester.renderObject<RenderBox>(find.byType(AppInlineFlowLayout));

      expect(flow.getMinIntrinsicWidth(double.infinity), 53);
      expect(flow.getMaxIntrinsicWidth(double.infinity), 53 + 159);
    });

    testWidgets('button and icon on one line: the icon sits on the button baseline (1550)', (tester) async {
      await _pump(tester, _manage(), width: 208.16);

      expect(rect(tester, _a).right, 208.16);
      expect(rect(tester, _a).top, 0);
      expect(rect(tester, _b).right, closeTo(208.16 - 124.59 - 10, 0.001));
      expect(rect(tester, _b).top, 2, reason: 'icon bottom 21 = button baseline 23');
      expect(tester.getSize(find.byType(AppInlineFlowLayout)).height, 38);
    });

    testWidgets('the icon wraps under the button, on the reading side (1250)', (tester) async {
      await _pump(tester, _manage(), width: 157.78);

      expect(rect(tester, _b).right, 157.78);
      expect(rect(tester, _b).top, 38);
      expect(tester.getSize(find.byType(AppInlineFlowLayout)).height, 64);
    });

    testWidgets('an unbreakable child counts whole in the narrowest width, with its margin', (tester) async {
      await _pump(tester, _manage(), width: 300);
      final flow = tester.renderObject<RenderBox>(find.byType(AppInlineFlowLayout));

      expect(flow.getMinIntrinsicWidth(double.infinity), closeTo(134.59, 0.001));
      expect(flow.getMaxIntrinsicWidth(double.infinity), closeTo(160.59, 0.001));
    });

    testWidgets('left to right, lines start on the left', (tester) async {
      await _pump(tester, _manage(), width: 300, direction: TextDirection.ltr);

      expect(rect(tester, _a).left, 0);
      expect(rect(tester, _b).left, closeTo(134.59, 0.001));
    });

    testWidgets('a child without a fixed baseline uses its text baseline', (tester) async {
      await _pump(
        tester,
        const AppInlineFlowLayout(
          children: [
            Text('خط', key: _a, style: TextStyle(fontSize: 20)),
            AppInlineFlowItem(baseline: 30, child: SizedBox(key: _b, width: 10, height: 40)),
          ],
        ),
        width: 300,
      );
      final painter = TextPainter(
        text: const TextSpan(text: 'خط', style: TextStyle(fontSize: 20)),
        textDirection: TextDirection.rtl,
      )..layout();
      final text = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      painter.dispose();

      expect(rect(tester, _a).top + text, closeTo(rect(tester, _b).top + 30, 0.001));
    });
  });

  group('AppFrGridLayout', () {
    Widget grid() {
      return const AppFrGridLayout(
        gap: 10,
        children: [
          AppInlineFlowLayout(
            children: [
              AppInlineFlowItem(breakable: true, child: SizedBox(key: _a, width: 33.23, height: 14)),
              AppInlineFlowItem(fillCap: 180, defaultWidth: 159, child: SizedBox(height: 38)),
            ],
          ),
          AppInlineFlowLayout(
            children: [
              AppInlineFlowItem(breakable: true, child: SizedBox(key: _b, width: 30.86, height: 14)),
              AppInlineFlowItem(fillCap: 180, defaultWidth: 159, child: SizedBox(key: _c, height: 38)),
            ],
          ),
        ],
      );
    }

    testWidgets('equal columns when every column fits', (tester) async {
      await _pump(tester, grid(), width: 412.67);

      expect(rect(tester, _a).right, closeTo(412.67, 0.001), reason: 'first column on the right');
      expect(rect(tester, _b).right, closeTo((412.67 - 10) / 2, 0.001));
      expect(rect(tester, _c).width, 180);
    });

    testWidgets('too narrow: each column keeps its own narrowest width (360)', (tester) async {
      await _pump(tester, grid(), width: 74.09);

      expect(tester.getRect(find.byType(AppInlineFlowLayout).first).width, closeTo(33.23, 0.001));
      expect(tester.getRect(find.byType(AppInlineFlowLayout).last).width, closeTo(30.86, 0.001));
    });

    testWidgets('intrinsic widths of a grid: narrowest added up, widest columns all as wide as the widest', (
      tester,
    ) async {
      await _pump(tester, grid(), width: 500);
      final gridBox = tester.renderObject<RenderBox>(find.byType(AppFrGridLayout));

      expect(gridBox.getMinIntrinsicWidth(double.infinity), closeTo(33.23 + 30.86 + 10, 0.001));
      expect(gridBox.getMaxIntrinsicWidth(double.infinity), closeTo(2 * (33.23 + 159) + 10, 0.001));
    });
  });
}
