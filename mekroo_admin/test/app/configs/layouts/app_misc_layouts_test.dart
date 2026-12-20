import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/layouts/app_focus_ring_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_panel_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../helpers/pump_app.dart';

Color? _iconColor(WidgetTester tester) => tester.widget<Icon>(find.byType(Icon)).color;

Future<void> _hover(WidgetTester tester, Finder finder) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(finder));
  await tester.pumpAndSettle();
}

void main() {
  group('AppIconButtonLayout', () {
    testWidgets('rests in #8f9c94 with 5px padding and the title tooltip', (tester) async {
      await pumpAtWidth(tester, AppIconButtonLayout(icon: LucideIcons.x, tooltip: 'حذف النقطة', onPressed: () {}));

      expect(_iconColor(tester), AppColors.iconButton);
      expect(
        tester
            .widget<Padding>(
              find.descendant(of: find.byType(AppIconButtonLayout), matching: find.byType(Padding)).first,
            )
            .padding,
        const EdgeInsets.all(5),
      );
      expect(tester.widget<Tooltip>(find.byType(Tooltip)).message, 'حذف النقطة');
    });

    testWidgets('danger variant turns #c25555 on hover, the plain one does not', (tester) async {
      await pumpAtWidth(
        tester,
        AppIconButtonLayout(icon: LucideIcons.trash2, tooltip: 'حذف المسار', isDanger: true, onPressed: () {}),
      );
      await _hover(tester, find.byType(AppIconButtonLayout));
      expect(_iconColor(tester), AppColors.danger);
    });

    testWidgets('plain variant darkens to the text color on hover (deviation D1 of 009)', (tester) async {
      await pumpAtWidth(tester, AppIconButtonLayout(icon: LucideIcons.x, tooltip: 'حذف النقطة', onPressed: () {}));
      await _hover(tester, find.byType(AppIconButtonLayout));
      expect(_iconColor(tester), AppColors.text);
    });
  });

  group('AppPanelLayout', () {
    for (final width in kParityWidths) {
      testWidgets('matches .panel at $width px', (tester) async {
        await pumpAtWidth(tester, const AppPanelLayout(child: SizedBox(width: 100, height: 20)), width: width);

        final container = tester.widget<Container>(find.byType(Container).first);
        expect(container.padding, EdgeInsets.all(width <= 650 ? 15 : 24));
        expect(container.constraints!.minHeight, 300);
        final decoration = container.decoration! as BoxDecoration;
        expect(decoration.color, AppColors.white);
        expect((decoration.border! as Border).top.color, AppColors.panelBorder);
        expect(decoration.borderRadius, BorderRadius.circular(12));
      });
    }
  });

  testWidgets('AppLiveDotLayout is a 6px #39aa65 dot', (tester) async {
    await pumpAtWidth(tester, const AppLiveDotLayout());
    expect(tester.getSize(find.byType(AppLiveDotLayout)), const Size(6, 6));
    final container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect((container.decoration! as BoxDecoration).color, AppColors.live);
  });

  group('AppPressableLayout', () {
    testWidgets('pointer cursor, Enter activates, focus ring for keyboard focus', (tester) async {
      var taps = 0;
      await pumpAtWidth(tester, AppPressableLayout(onTap: () => taps++, child: const SizedBox(width: 40, height: 40)));

      expect(
        tester
            .widget<MouseRegion>(
              find.descendant(of: find.byType(AppPressableLayout), matching: find.byType(MouseRegion)).first,
            )
            .cursor,
        SystemMouseCursors.click,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(tester.widget<AppFocusRingLayout>(find.byType(AppFocusRingLayout)).visible, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('scales to 0.97 while pressed', (tester) async {
      await pumpAtWidth(tester, AppPressableLayout(onTap: () {}, child: const SizedBox(width: 40, height: 40)));

      final gesture = await tester.startGesture(tester.getCenter(find.byType(AppPressableLayout)));
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 0.97);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });

    testWidgets('reduced motion: the press scale has no duration', (tester) async {
      await pumpAtWidth(
        tester,
        AppPressableLayout(onTap: () {}, child: const SizedBox(width: 40, height: 40)),
        disableAnimations: true,
      );
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).duration, Duration.zero);
    });
  });
}
