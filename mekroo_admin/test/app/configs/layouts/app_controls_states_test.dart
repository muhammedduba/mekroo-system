import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_focus_ring_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_link_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_select_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../helpers/pump_app.dart';

/// Whether the focus ring painted around [of] is currently visible.
bool _ringVisible(WidgetTester tester, Finder of) {
  final paint = tester.widget<CustomPaint>(
    find
        .descendant(
          of: find.descendant(of: of, matching: find.byType(AppFocusRingLayout)),
          matching: find.byType(CustomPaint),
        )
        .first,
  );
  return (paint.foregroundPainter! as dynamic).visible as bool;
}

double _pressedScale(WidgetTester tester, Finder of) =>
    tester.widget<AnimatedScale>(find.descendant(of: of, matching: find.byType(AnimatedScale)).first).scale;

Future<void> _tabTo(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

void main() {
  const items = [AppSelectItem(value: 'aleppo', label: 'حلب'), AppSelectItem(value: 'damascus', label: 'دمشق')];

  for (final width in kParityWidths) {
    group('at $width px', () {
      testWidgets('button: pressed scale and keyboard focus ring', (tester) async {
        await pumpAtWidth(
          tester,
          AppButtonLayout(label: 'تصدير البيانات', onPressed: () {}),
          width: width,
        );
        final button = find.byType(AppButtonLayout);

        expect(_ringVisible(tester, button), isFalse);
        await _tabTo(tester);
        expect(_ringVisible(tester, button), isTrue);

        final gesture = await tester.startGesture(tester.getCenter(button));
        await tester.pumpAndSettle();
        expect(_pressedScale(tester, button), 0.97);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(_pressedScale(tester, button), 1);
      });

      testWidgets('icon button: rest color, pressed scale and keyboard focus ring', (tester) async {
        await pumpAtWidth(
          tester,
          AppIconButtonLayout(icon: LucideIcons.trash2, tooltip: 'حذف المسار', isDanger: true, onPressed: () {}),
          width: width,
        );
        final button = find.byType(AppIconButtonLayout);

        expect(tester.widget<Icon>(find.byType(Icon)).color, AppColors.iconButton);
        await _tabTo(tester);
        expect(_ringVisible(tester, button), isTrue);

        final gesture = await tester.startGesture(tester.getCenter(button));
        await tester.pumpAndSettle();
        expect(_pressedScale(tester, button), 0.97);
        await gesture.up();
        await tester.pumpAndSettle();
      });

      testWidgets('select: input style and keyboard focus ring', (tester) async {
        await pumpAtWidth(
          tester,
          SizedBox(
            width: 260,
            child: AppSelectLayout<String>(value: 'aleppo', items: items, onChanged: (_) {}),
          ),
          width: width,
        );
        final select = find.byType(AppSelectLayout<String>);

        final box = tester.widget<Container>(find.descendant(of: select, matching: find.byType(Container)).first);
        final decoration = box.decoration! as BoxDecoration;
        expect((decoration.border! as Border).top.color, AppColors.fieldBorder);
        expect(decoration.borderRadius, BorderRadius.circular(8));
        expect(box.padding, const EdgeInsets.all(11));

        expect(_ringVisible(tester, select), isFalse);
        await _tabTo(tester);
        expect(_ringVisible(tester, select), isTrue);
      });

      testWidgets('number field: clamp and focus ring on any focus', (tester) async {
        double? committed;
        await pumpAtWidth(
          tester,
          SizedBox(
            width: 260,
            child: AppNumberFieldLayout(value: 20, onChanged: (v) => committed = v, min: 1, max: 120),
          ),
          width: width,
        );
        final field = find.byType(AppNumberFieldLayout);

        await tester.tap(find.byType(TextField));
        await tester.pump();
        expect(_ringVisible(tester, field), isTrue, reason: 'inputs show the outline on mouse focus too');

        await tester.enterText(find.byType(TextField), '500');
        await tester.pump();
        expect(committed, 120);
      });

      testWidgets('text field: focus ring on any focus', (tester) async {
        await pumpAtWidth(
          tester,
          SizedBox(
            width: 260,
            child: AppTextFieldLayout(value: 'A/1', onChanged: (_) {}),
          ),
          width: width,
        );
        final field = find.byType(AppTextFieldLayout);

        expect(_ringVisible(tester, field), isFalse);
        await tester.tap(find.byType(TextField));
        await tester.pump();
        expect(_ringVisible(tester, field), isTrue);
      });

      testWidgets('live dot: 6px, live and unsaved colors', (tester) async {
        await pumpAtWidth(
          tester,
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLiveDotLayout(),
              AppLiveDotLayout(color: AppColors.unsaved),
            ],
          ),
          width: width,
        );

        final dots = tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer)).toList();
        expect(tester.getSize(find.byType(AppLiveDotLayout).first), const Size(6, 6));
        expect((dots.first.decoration! as BoxDecoration).color, AppColors.live);
        expect((dots.last.decoration! as BoxDecoration).color, AppColors.unsaved);
      });
    });
  }

  group('links and hover (009)', () {
    Future<void> hover(WidgetTester tester, Finder finder) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(finder));
      await tester.pumpAndSettle();
    }

    Color iconColor(WidgetTester tester) => tester.widget<Icon>(find.byType(Icon)).color!;

    testWidgets('a link is announced as a link, not a button, and gets its hover state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAtWidth(
        tester,
        AppLinkLayout(
          onPressed: () {},
          semanticsLabel: 'عرض تصميم التطبيق',
          url: Uri.parse('https://example.com'),
          builder: (context, isHovered) => Text(isHovered ? 'hovered' : 'rest'),
        ),
      );

      expect(
        tester.getSemantics(find.byType(AppLinkLayout)),
        isSemantics(label: 'عرض تصميم التطبيق', isLink: true, isButton: false, hasTapAction: true),
      );
      expect(find.text('rest'), findsOneWidget);

      await hover(tester, find.byType(AppLinkLayout));
      expect(find.text('hovered'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('plain icon button: hover gives the text color (D1)', (tester) async {
      await pumpAtWidth(tester, AppIconButtonLayout(icon: LucideIcons.x, tooltip: 'إلغاء', onPressed: () {}));
      expect(iconColor(tester), AppColors.iconButton);
      await hover(tester, find.byType(AppIconButtonLayout));
      expect(iconColor(tester), AppColors.text);
    });

    testWidgets('danger icon button hovers to the danger color', (tester) async {
      await pumpAtWidth(
        tester,
        AppIconButtonLayout(icon: LucideIcons.trash2, tooltip: 'حذف المدينة', isDanger: true, onPressed: () {}),
      );
      await hover(tester, find.byType(AppIconButtonLayout));
      expect(iconColor(tester), AppColors.danger);
    });

    testWidgets('a disabled icon button keeps its rest color under the pointer', (tester) async {
      await pumpAtWidth(
        tester,
        const AppIconButtonLayout(icon: LucideIcons.arrowUp, tooltip: 'تحريك لأعلى', onPressed: null),
      );
      await hover(tester, find.byType(AppIconButtonLayout));
      expect(iconColor(tester), AppColors.iconButton);
    });
  });
}
