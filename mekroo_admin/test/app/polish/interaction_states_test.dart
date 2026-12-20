import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_focus_ring_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_link_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_select_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_item_view.dart';

import '../../helpers/pump_app.dart';

/// The interaction inventory of specs/009-polish-and-parity/contracts/polish-ui.md §1, row by row, in
/// the real app: rest and hover looks, cursors, the keyboard-only ring, the disabled look and the role.
void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  late TestGesture mouse;

  Future<void> pointAt(WidgetTester tester, Finder finder) async {
    await mouse.moveTo(tester.getCenter(finder));
    await tester.pumpAndSettle();
  }

  Future<void> pointAway(WidgetTester tester) async {
    await mouse.moveTo(const Offset(1, 899));
    await tester.pumpAndSettle();
  }

  Future<void> boot(WidgetTester tester, String path, {Duration latency = Duration.zero}) async {
    await pumpShellAt(tester, path: path, latency: latency);
    mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 899));
    addTearDown(mouse.removePointer);
  }

  Color? boxColor(WidgetTester tester, Finder of) =>
      (tester
                  .widget<AnimatedContainer>(find.descendant(of: of, matching: find.byType(AnimatedContainer)).first)
                  .decoration
              as BoxDecoration?)
          ?.color;

  MouseCursor cursorOf(WidgetTester tester, Finder of) => tester
      .widget<MouseRegion>(
        find
            .descendant(
              of: find.descendant(of: of, matching: find.byType(AppPressableLayout)),
              matching: find.byType(MouseRegion),
            )
            .first,
      )
      .cursor;

  bool ringVisible(WidgetTester tester, Finder of) {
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

  Finder button(String label) => find.widgetWithText(AppButtonLayout, label);
  Finder nav(String label) => find.byWidgetPredicate((w) => w is ShellNavItemView && w.label == label);
  Finder link(String label) => find.byWidgetPredicate((w) => w is AppLinkLayout && w.semanticsLabel.startsWith(label));

  testWidgets('.button and .button.primary: CSS hover colors, pointer cursor, ring only from the keyboard', (
    tester,
  ) async {
    await boot(tester, '/');

    final export = button('تصدير البيانات');
    final save = button('حفظ التغييرات');
    expect(boxColor(tester, export), AppColors.white);
    expect(boxColor(tester, save), AppColors.buttonPrimary);
    expect(cursorOf(tester, export), SystemMouseCursors.click);

    await pointAt(tester, export);
    expect(boxColor(tester, export), AppColors.buttonHover);
    await pointAt(tester, save);
    expect(boxColor(tester, save), AppColors.buttonPrimaryHover);
    expect(boxColor(tester, export), AppColors.white);

    // A click shows no ring (`:focus-visible`)
    await tester.tap(export);
    await tester.pumpAndSettle();
    expect(ringVisible(tester, export), isFalse);
  });

  testWidgets('nav items: an inactive item takes the hover background (D1); the active one keeps its own', (
    tester,
  ) async {
    await boot(tester, '/');

    final routes = nav('المسارات');
    final home = nav('الرئيسية');
    expect(boxColor(tester, routes), AppColors.transparent);
    await pointAt(tester, routes);
    expect(boxColor(tester, routes), AppColors.buttonHover);
    expect(cursorOf(tester, routes), SystemMouseCursors.click);

    await pointAt(tester, home);
    expect(boxColor(tester, home), AppColors.navItemActiveBackground);
    expect(boxColor(tester, routes), AppColors.transparent);
  });

  testWidgets('links: announced as links; the brand fades, the design link underlines (D1)', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester, '/');

    final brand = link('مكــروو');
    final design = link('عرض تصميم التطبيق');
    for (final finder in [brand, design]) {
      expect(tester.getSemantics(finder), isSemantics(isLink: true, isButton: false));
      expect(cursorOf(tester, finder), SystemMouseCursors.click);
    }

    double brandOpacity() => tester
        .widget<AnimatedOpacity>(find.descendant(of: brand, matching: find.byType(AnimatedOpacity)).first)
        .opacity;
    expect(brandOpacity(), AppConstants.opacity01);
    await pointAt(tester, brand);
    expect(brandOpacity(), AppConstants.opacityLinkHover);

    TextDecoration? designDecoration() =>
        tester.widget<Text>(find.descendant(of: design, matching: find.byType(Text))).style!.decoration;
    expect(designDecoration(), TextDecoration.none);
    await pointAt(tester, design);
    expect(designDecoration(), TextDecoration.underline);
    semantics.dispose();
  });

  testWidgets('map attribution is a link that underlines under the pointer (D1)', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester, '/routes');

    final attribution = link('©');
    await tester.ensureVisible(attribution);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(attribution), isSemantics(isLink: true, isButton: false));
    TextDecoration? decoration() =>
        tester.widget<Text>(find.descendant(of: attribution, matching: find.byType(Text))).style!.decoration;
    expect(decoration(), TextDecoration.none);
    await pointAt(tester, attribution);
    expect(decoration(), TextDecoration.underline);
    semantics.dispose();
  });

  testWidgets('danger icon button (city delete): #8f9c94 at rest, #c25555 under the pointer', (tester) async {
    await boot(tester, '/cities');

    final delete = find.byWidgetPredicate((w) => w is AppIconButtonLayout && w.tooltip == 'حذف المدينة').first;
    Color iconColor() => tester.widget<Icon>(find.descendant(of: delete, matching: find.byType(Icon))).color!;
    expect(iconColor(), AppColors.iconButton);
    await pointAt(tester, delete);
    expect(iconColor(), AppColors.danger);
    await pointAway(tester);
    expect(iconColor(), AppColors.iconButton);
  });

  testWidgets('save while saving: 40% opacity, not-allowed cursor, no hover color, no ring stop', (tester) async {
    await boot(tester, '/settings', latency: const Duration(seconds: 1));

    final save = button('حفظ التغييرات');
    await tester.tap(save);
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.widget<Opacity>(find.descendant(of: save, matching: find.byType(Opacity)).first).opacity, 0.4);
    expect(cursorOf(tester, save), SystemMouseCursors.forbidden);
    await mouse.moveTo(tester.getCenter(save));
    await tester.pump(const Duration(milliseconds: 200));
    expect(boxColor(tester, save), AppColors.buttonPrimary);

    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the keyboard ring shows on Tab', (tester) async {
    await pumpShellAt(tester);

    // Brand, then the first nav item
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final home = nav('الرئيسية');
    expect(ringVisible(tester, home), isTrue);
  });

  testWidgets("a select keeps Chrome's default arrow; buttons show the pointer", (tester) async {
    await boot(tester, '/routes');

    final select = find.byWidgetPredicate((widget) => widget is AppSelectLayout);
    final cursors = tester
        .widgetList<MouseRegion>(find.descendant(of: select, matching: find.byType(MouseRegion)))
        .map((region) => region.cursor)
        .where((cursor) => cursor != MouseCursor.defer)
        .toSet();
    expect(cursors, {SystemMouseCursors.basic});
    expect(cursorOf(tester, button('مسار جديد')), SystemMouseCursors.click);
  });
}
