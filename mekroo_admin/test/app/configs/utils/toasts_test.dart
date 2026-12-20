import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/utils/toasts/messages_toasts.dart';

import '../../../helpers/pump_app.dart';

void main() {
  const saved = 'تم حفظ شبكة المسارات بنجاح';

  testWidgets('toast looks like .toast, sits bottom center and is gone after 4 s', (tester) async {
    await pumpAtWidth(tester, const SizedBox());

    showToast(saved);
    await tester.pumpAndSettle();

    expect(find.text(saved), findsOneWidget);
    final box = tester.widget<Container>(find.ancestor(of: find.text(saved), matching: find.byType(Container)).first);
    final decoration = box.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.toastBackground);
    expect(decoration.borderRadius, BorderRadius.circular(10));
    expect(box.padding, const EdgeInsets.symmetric(vertical: 15, horizontal: 25));
    expect(tester.widget<Icon>(find.byIcon(LucideIcons.check)).size, 18);
    expect(tester.widget<Text>(find.text(saved)).style!.color, AppColors.white);

    // Bottom center, 30px above the bottom edge.
    final rect = tester.getRect(find.byType(Container).last);
    expect(rect.center.dx, closeTo(tester.view.physicalSize.width / 2, 1));
    expect(kTestHeight - rect.bottom, closeTo(30, 1));

    await tester.pump(const Duration(milliseconds: 4000));
    await tester.pumpAndSettle();
    expect(find.text(saved), findsNothing);
  });

  testWidgets('a new toast replaces the current one', (tester) async {
    await pumpAtWidth(tester, const SizedBox());

    showToast('أضف نقطتين على الأقل لتفعيل المسار');
    await tester.pump(const Duration(milliseconds: 300));
    showToast(saved);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text(saved), findsOneWidget);
    expect(find.text('أضف نقطتين على الأقل لتفعيل المسار'), findsNothing);

    await tester.pump(const Duration(milliseconds: 4500));
    await tester.pumpAndSettle();
  });
}
