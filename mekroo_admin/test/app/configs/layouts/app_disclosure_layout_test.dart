import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_disclosure_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../helpers/pump_app.dart';

const _summary = 'الإحداثيات ومدة التوقف';
const _style = TextStyle(fontSize: 8, color: Color(0xFF9BA99F));

Widget _disclosure() => SizedBox(
  width: 300,
  child: AppDisclosureLayout(
    summary: _summary,
    summaryStyle: _style,
    child: AppTextFieldLayout(label: 'خط العرض', value: '36.2', onChanged: (_) {}),
  ),
);

double _turns(WidgetTester tester) => tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns;

void main() {
  testWidgets('closed by default: only the summary shows, the marker points left in RTL', (tester) async {
    await pumpAtWidth(tester, _disclosure());

    expect(find.text(_summary), findsOneWidget);
    expect(find.text('خط العرض'), findsNothing);
    expect(_turns(tester), 0.5);
  });

  testWidgets('a click opens it with motion and turns the marker down; a second click closes it', (tester) async {
    await pumpAtWidth(tester, _disclosure());
    final closedHeight = tester.getSize(find.byType(AppDisclosureLayout)).height;

    await tester.tap(find.text(_summary));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final midHeight = tester.getSize(find.byType(AppDisclosureLayout)).height;
    await tester.pumpAndSettle();
    final openHeight = tester.getSize(find.byType(AppDisclosureLayout)).height;

    expect(find.text('خط العرض'), findsOneWidget);
    expect(_turns(tester), 0.25);
    expect(midHeight, greaterThan(closedHeight));
    expect(midHeight, lessThan(openHeight));

    await tester.tap(find.text(_summary));
    await tester.pumpAndSettle();
    expect(find.text('خط العرض'), findsNothing);
    expect(tester.getSize(find.byType(AppDisclosureLayout)).height, closedHeight);
  });

  testWidgets('keyboard: Tab reaches the summary, Enter opens; closed fields are not in the Tab order', (tester) async {
    await pumpAtWidth(tester, _disclosure());

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    // Only one focusable while closed: the second Tab comes back to the summary
    expect(find.byType(EditableText), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('خط العرض'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
  });

  testWidgets('the summary is a button reporting its expanded state', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpAtWidth(tester, _disclosure());

    SemanticsNode summaryNode() => tester.getSemantics(find.text(_summary));
    expect(summaryNode().flagsCollection.isButton, isTrue);
    expect(summaryNode().flagsCollection.isExpanded, Tristate.isFalse);
    expect(summaryNode().label, _summary);

    await tester.tap(find.text(_summary));
    await tester.pumpAndSettle();
    expect(summaryNode().flagsCollection.isExpanded, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('hovering the summary darkens it, with a pointer cursor', (tester) async {
    await pumpAtWidth(tester, _disclosure());
    Color? summaryColor() => tester
        .widget<AnimatedDefaultTextStyle>(
          find.ancestor(of: find.text(_summary), matching: find.byType(AnimatedDefaultTextStyle)).first,
        )
        .style
        .color;
    expect(summaryColor(), _style.color);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text(_summary)));
    await tester.pumpAndSettle();

    expect(summaryColor(), AppColors.text);
    final cursors = find
        .ancestor(of: find.text(_summary), matching: find.byType(MouseRegion))
        .evaluate()
        .map((element) => (element.widget as MouseRegion).cursor);
    expect(cursors, contains(SystemMouseCursors.click));
  });

  testWidgets('reduced motion opens it at once', (tester) async {
    await pumpAtWidth(tester, _disclosure(), disableAnimations: true);

    await tester.tap(find.text(_summary));
    await tester.pump();
    await tester.pump();
    expect(find.text('خط العرض'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
