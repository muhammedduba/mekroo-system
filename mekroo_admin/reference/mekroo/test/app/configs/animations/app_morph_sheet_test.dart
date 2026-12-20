import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo/app/configs/animations/app_morph_sheet.dart';

/// Content growing linearly from 100 to 300 pixels.
const double _collapsedContent = 100;
const double _expandedContent = 300;

void main() {
  Future<AnimationController> pumpSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => const MaterialApp(home: _SheetHost()),
      ),
    );
    // The resting heights are measured after the first frame.
    await tester.pump();

    return tester.state<_SheetHostState>(find.byType(_SheetHost)).controller;
  }

  double sheetHeight(WidgetTester tester) => tester.getSize(find.byType(AppMorphSheet)).height;

  Offset sheetCenter(WidgetTester tester) => tester.getCenter(find.byType(AppMorphSheet));

  testWidgets('the sheet is as tall as its content and follows the finger 1:1', (tester) async {
    final controller = await pumpSheet(tester);
    final collapsed = sheetHeight(tester);

    final gesture = await tester.startGesture(sheetCenter(tester));
    await gesture.moveBy(const Offset(0, -20)); // Wins the drag
    await tester.pump();
    final before = sheetHeight(tester);

    await gesture.moveBy(const Offset(0, -50));
    await tester.pump();
    expect(sheetHeight(tester) - before, moreOrLessEquals(50, epsilon: 0.01));

    // Released under half way: back to collapsed, exactly.
    await gesture.up();
    await tester.pumpAndSettle();
    expect(controller.value, 0);
    expect(sheetHeight(tester), collapsed);
  });

  testWidgets('released past half way it expands to the full content height', (tester) async {
    final controller = await pumpSheet(tester);
    final collapsed = sheetHeight(tester);

    final gesture = await tester.startGesture(sheetCenter(tester));
    await gesture.moveBy(const Offset(0, -20));
    await gesture.moveBy(const Offset(0, -130));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(controller.value, 1);
    expect(sheetHeight(tester), moreOrLessEquals(collapsed + _expandedContent - _collapsedContent));
  });

  testWidgets('a quick fling decides the direction even before half way', (tester) async {
    final controller = await pumpSheet(tester);

    // 80px of a 200px travel: a slow drag would fall back.
    await tester.fling(find.byType(AppMorphSheet), const Offset(0, -80), 1500);
    await tester.pumpAndSettle();
    expect(controller.value, 1);

    await tester.fling(find.byType(AppMorphSheet), const Offset(0, 80), 1500);
    await tester.pumpAndSettle();
    expect(controller.value, 0);
  });
}

class _SheetHost extends StatefulWidget {
  const _SheetHost();

  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: AppMorphSheet(
          controller: controller,
          maxHeight: 700,
          builder: (context, progress) => SizedBox(
            height: lerpDouble(_collapsedContent, _expandedContent, progress),
          ),
        ),
      ),
    );
  }
}
