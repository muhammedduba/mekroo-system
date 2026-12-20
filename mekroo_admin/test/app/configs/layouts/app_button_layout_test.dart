import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../helpers/pump_app.dart';

BoxDecoration _decoration(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(of: find.byType(AppButtonLayout), matching: find.byType(AnimatedContainer)),
  );
  return container.decoration! as BoxDecoration;
}

/// The padding inside the colored box (only the colors animate, 009).
EdgeInsets _padding(WidgetTester tester) {
  final content = find.descendant(of: find.byType(AppButtonLayout), matching: find.byType(Row)).first;
  final padding = tester.widget<Padding>(find.ancestor(of: content, matching: find.byType(Padding)).first);
  return padding.padding as EdgeInsets;
}

MouseCursor _cursor(WidgetTester tester) => tester
    .widget<MouseRegion>(find.descendant(of: find.byType(AppButtonLayout), matching: find.byType(MouseRegion)).first)
    .cursor;

double _fontSize(WidgetTester tester) => tester.widget<Text>(find.text('حفظ التغييرات')).style!.fontSize!;

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(find.byType(AppButtonLayout)));
  await tester.pumpAndSettle();
  return gesture;
}

void main() {
  for (final width in kParityWidths) {
    group('at $width px', () {
      final isLaptopDown = width <= 1200;

      testWidgets('normal button: rest, hover, sizes', (tester) async {
        await pumpAtWidth(
          tester,
          AppButtonLayout(label: 'حفظ التغييرات', icon: LucideIcons.save, onPressed: () {}),
          width: width,
        );

        final decoration = _decoration(tester);
        expect(decoration.color, AppColors.white);
        expect((decoration.border! as Border).top.color, AppColors.buttonBorder);
        expect(decoration.borderRadius, BorderRadius.circular(8));
        expect(
          _padding(tester),
          isLaptopDown ? const EdgeInsets.all(10) : const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
        );
        expect(_fontSize(tester), isLaptopDown ? 10 : 11);

        await _hover(tester);
        expect(_decoration(tester).color, AppColors.buttonHover);
      });

      testWidgets('primary button: colors, hover, shadow', (tester) async {
        await pumpAtWidth(
          tester,
          AppButtonLayout(label: 'حفظ التغييرات', variant: AppButtonVariantEnum.primary, onPressed: () {}),
          width: width,
        );

        expect(_decoration(tester).color, AppColors.buttonPrimary);
        expect(_decoration(tester).boxShadow!.single.color, AppColors.buttonPrimaryShadow);
        expect(tester.widget<Text>(find.text('حفظ التغييرات')).style!.color, AppColors.white);

        await _hover(tester);
        expect(_decoration(tester).color, AppColors.buttonPrimaryHover);
      });

      testWidgets('small button keeps 7×9 / 10px at every width', (tester) async {
        await pumpAtWidth(
          tester,
          AppButtonLayout(label: 'حفظ التغييرات', isSmall: true, onPressed: () {}),
          width: width,
        );

        expect(_padding(tester), const EdgeInsets.symmetric(vertical: 7, horizontal: 9));
        expect(_fontSize(tester), 10);
      });
    });
  }

  testWidgets('disabled button: opacity 0.4, not-allowed cursor, no hover, no tap', (tester) async {
    await pumpAtWidth(tester, const AppButtonLayout(label: 'حفظ التغييرات', onPressed: null));

    expect(
      tester
          .widget<Opacity>(find.descendant(of: find.byType(AppButtonLayout), matching: find.byType(Opacity)).first)
          .opacity,
      0.4,
    );

    expect(_cursor(tester), SystemMouseCursors.forbidden);
    await _hover(tester);
    expect(_decoration(tester).color, AppColors.white);

    await tester.tap(find.byType(AppButtonLayout), warnIfMissed: false);
  });

  testWidgets('enabled button shows a pointer cursor and fires on tap and on Enter', (tester) async {
    var taps = 0;
    await pumpAtWidth(tester, AppButtonLayout(label: 'حفظ التغييرات', onPressed: () => taps++));

    expect(_cursor(tester), SystemMouseCursors.click);

    await tester.tap(find.byType(AppButtonLayout));
    await tester.pumpAndSettle();
    expect(taps, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 2);
  });
}
