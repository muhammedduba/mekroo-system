import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_field_bubble_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_modal_layout.dart';

import '../../../helpers/pump_app.dart';

const _first = Key('first');
const _second = Key('second');

void main() {
  for (final (width, padding) in [(1550.0, 30.0), (650.0, 22.0)]) {
    testWidgets('at $width px: 440 wide, $padding px padding, the heading then children 20px apart', (tester) async {
      var closed = 0;
      await pumpAtWidth(
        tester,
        AppModalLayout(
          title: 'إضافة مدينة',
          onClose: () => closed++,
          children: const [
            SizedBox(key: _first, height: 59),
            SizedBox(key: _second, height: 38),
          ],
        ),
        width: width,
      );

      final card = tester.getRect(
        find.descendant(of: find.byType(AppModalLayout), matching: find.byType(Container)).first,
      );
      expect(card.width, 440);
      final first = tester.getRect(find.byKey(_first));
      expect(first.width, 440 - 2 * padding);
      expect(first.left - card.left, padding);
      expect(tester.getRect(find.byKey(_second)).top - first.bottom, 20);
      expect(first.top - tester.getRect(find.text('إضافة مدينة')).bottom, greaterThanOrEqualTo(20));

      await tester.tap(find.byTooltip(AppStrings.confirmCancel.tr));
      await tester.pump();
      expect(closed, 1);
    });
  }

  testWidgets('the bubble shows under its field only with a message, wrapping inside narrow fields', (tester) async {
    await pumpAtWidth(
      tester,
      const SizedBox(
        width: 185,
        child: AppFieldBubbleLayout(
          message: 'يجب أن تكون القيمة أكبر من أو تساوي -٨٥.',
          child: SizedBox(key: _first, height: 38),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('يجب أن تكون القيمة أكبر من أو تساوي -٨٥.'), findsOneWidget);
    expect(
      tester.getRect(find.text('يجب أن تكون القيمة أكبر من أو تساوي -٨٥.')).top,
      greaterThan(tester.getRect(find.byKey(_first)).bottom),
    );

    await pumpAtWidth(tester, const AppFieldBubbleLayout(message: null, child: SizedBox(key: _first, height: 38)));
    expect(find.byType(Text), findsNothing);
    Get.reset();
  });
}
