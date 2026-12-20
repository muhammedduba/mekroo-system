import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/utils/show_alert_dialog.dart';

import '../../../helpers/pump_app.dart';

const _question = 'حذف هذا المسار وجميع نقاطه؟';

/// Opens the dialog from a button and records its answer.
class _Opener extends StatelessWidget {
  final ValueChanged<bool> onResult;

  const _Opener({required this.onResult});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () async => onResult(await showAlertDialog(context: context, title: _question)),
      child: const Text('open'),
    );
  }
}

Future<List<bool>> _open(WidgetTester tester) async {
  final results = <bool>[];
  await pumpAtWidth(tester, _Opener(onResult: results.add));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  testWidgets('shows the original question in the .modal box over the .overlay scrim', (tester) async {
    await _open(tester);

    expect(find.text(_question), findsOneWidget);
    final modal = tester.widget<Container>(
      find.ancestor(of: find.text(_question), matching: find.byType(Container)).first,
    );
    final decoration = modal.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.white);
    expect(decoration.borderRadius, BorderRadius.circular(18));
    expect(modal.padding, const EdgeInsets.all(30));
    expect(modal.constraints!.maxWidth, 440);

    final barrier = tester.widgetList<ModalBarrier>(find.byType(ModalBarrier)).last;
    expect(barrier.color, AppColors.overlayScrim);
  });

  testWidgets('confirm returns true', (tester) async {
    final results = await _open(tester);
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('cancel returns false', (tester) async {
    final results = await _open(tester);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(results, [false]);
  });

  testWidgets('Esc returns false', (tester) async {
    final results = await _open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(results, [false]);
  });

  testWidgets('tapping the backdrop returns false', (tester) async {
    final results = await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(results, [false]);
  });

  testWidgets('focus starts on cancel, Tab stays in the dialog, Enter on confirm returns true', (tester) async {
    final results = await _open(tester);

    FocusNode focused() => FocusManager.instance.primaryFocus!;
    bool isInsideButton(String label) => find
        .ancestor(of: find.text(label), matching: find.byType(AppButtonLayout))
        .evaluate()
        .any(
          (element) =>
              focused().context != null &&
              (focused().context! as Element).findAncestorWidgetOfExactType<AppButtonLayout>() == element.widget,
        );

    expect(isInsideButton('إلغاء'), isTrue);

    // Tab cycles between the dialog controls only (X, confirm, cancel).
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        (focused().context! as Element).findAncestorWidgetOfExactType<TextButton>(),
        isNull,
        reason: 'focus left the dialog',
      );
    }

    while (!isInsideButton('حذف')) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  testWidgets('Tab and Shift+Tab wrap inside the dialog; the focus returns to the opener on close', (tester) async {
    await pumpAtWidth(tester, _Opener(onResult: (_) {}));
    // Keyboard-open, like a keyboard user: the opener has the focus when the dialog opens
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final opener = FocusManager.instance.primaryFocus;
    expect((opener!.context! as Element).findAncestorWidgetOfExactType<TextButton>(), isNotNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    final start = FocusManager.instance.primaryFocus;
    final seen = <FocusNode>[];
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      seen.add(FocusManager.instance.primaryFocus!);
    }
    // X, confirm and cancel: the third Tab is back on the start
    expect(seen.last, start);
    expect(seen.toSet(), hasLength(3));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, seen[1]);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, opener);
  });
}
