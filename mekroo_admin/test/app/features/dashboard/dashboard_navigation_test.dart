import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/dashboard_page.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/routes_page.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_item_view.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';
import 'package:flutter/widgets.dart';

import '../../../helpers/pump_app.dart';

AppPages get _router => Get.find<AppPages>();

Finder get _button => find.widgetWithText(AppButtonLayout, AppStrings.openRoutes.tr);

bool _routesActive(WidgetTester tester) => tester
    .widget<ShellNavItemView>(
      find.byWidgetPredicate((widget) => widget is ShellNavItemView && widget.label == AppStrings.navRoutes.tr),
    )
    .isCurrent;

void main() {
  tearDown(Get.reset);

  testWidgets('"استعراض المسارات" opens /routes like the sidebar, and back returns to /', (tester) async {
    await pumpShellAt(tester);
    final entries = _router.navigationHistory.length;

    await tester.ensureVisible(_button);
    await tester.tap(_button);
    await tester.pumpAndSettle();

    expect(_router.urlState.path, '/routes');
    expect(find.byType(RoutesPage), findsOneWidget);
    expect(_routesActive(tester), isTrue);
    expect(_router.navigationHistory.length, entries + 1);

    _router.navigationHistory.back();
    await tester.pumpAndSettle();
    expect(_router.urlState.path, '/');
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('the keyboard reaches the button after the heading actions; Enter opens the routes', (tester) async {
    await pumpShellAt(tester);

    String? focused() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<AppPressableLayout>()
        ?.semanticsLabel;

    for (var i = 0; i < 12 && focused() != AppStrings.openRoutes.tr; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(focused(), AppStrings.openRoutes.tr);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_router.urlState.path, '/routes');
  });

  testWidgets('the button shows the pointer cursor', (tester) async {
    await pumpShellAt(tester);

    final region = tester.widget<MouseRegion>(find.descendant(of: _button, matching: find.byType(MouseRegion)).first);
    expect(region.cursor, SystemMouseCursors.click);
  });
}
