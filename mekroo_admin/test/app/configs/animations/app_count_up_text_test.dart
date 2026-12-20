import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/animations/app_count_up_text.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';

const _half = Duration(milliseconds: AppConstants.valueAnimationDuration ~/ 2);
const _full = Duration(milliseconds: AppConstants.valueAnimationDuration);

Future<void> pumpCount(WidgetTester tester, num value, {int decimals = 0, bool reduceMotion = false}) {
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: AppCountUpText(value: value, decimals: decimals, style: const TextStyle()),
      ),
    ),
  );
}

String shown(WidgetTester tester) => tester.widget<Text>(find.byType(Text)).textSpan!.toPlainText();

void main() {
  test('format: whole values are rounded, others keep their decimals like toFixed', () {
    expect(AppCountUpText.format(6.6, 0), '7');
    expect(AppCountUpText.format(5.5, 1), '5.5');
    expect(AppCountUpText.format(2, 1), '2.0');
    expect(AppCountUpText.format(7 / 3, 1), '2.3');
  });

  testWidgets('counts up from 0 and ends exactly on the value', (tester) async {
    await pumpCount(tester, 120);
    expect(shown(tester), '0');

    await tester.pump(_half);
    final middle = int.parse(shown(tester));
    expect(middle, inExclusiveRange(0, 120));

    await tester.pump(_full);
    expect(shown(tester), '120');
  });

  testWidgets('a new value animates from the current one, not from 0', (tester) async {
    await pumpCount(tester, 10.0, decimals: 1);
    await tester.pump(_full);
    expect(shown(tester), '10.0');

    await pumpCount(tester, 20.0, decimals: 1);
    await tester.pump(const Duration(milliseconds: 16));
    expect(double.parse(shown(tester)), inInclusiveRange(10, 20));

    await tester.pump(_full);
    expect(shown(tester), '20.0');
  });

  testWidgets('reduced motion shows the final value on the first frame', (tester) async {
    await pumpCount(tester, 42, reduceMotion: true);

    expect(shown(tester), '42');
  });

  testWidgets('screen readers get the final text during the animation', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCount(tester, 75);
    await tester.pump(_half);

    expect(find.bySemanticsLabel('75'), findsOneWidget);
    expect(shown(tester), isNot('75'));
    semantics.dispose();
  });
}
