import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/app_field_style_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_select_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../helpers/pump_app.dart';

/// Keeps a controlled value in a parent, like the React state of the original.
class _Host<T> extends StatefulWidget {
  final T initial;
  final Widget Function(T value, ValueChanged<T> onChanged) builder;
  final ValueChanged<T>? onCommit;

  const _Host({required this.initial, required this.builder, this.onCommit});

  @override
  State<_Host<T>> createState() => _HostState<T>();
}

class _HostState<T> extends State<_Host<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: widget.builder(_value, (value) {
        setState(() => _value = value);
        widget.onCommit?.call(value);
      }),
    );
  }
}

DecoratedBox _fieldBox(WidgetTester tester, Type of) =>
    tester.widget<DecoratedBox>(find.descendant(of: find.byType(of), matching: find.byType(DecoratedBox)).first);

String _text(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  group('AppTextFieldLayout', () {
    for (final width in kParityWidths) {
      testWidgets('label + outlined field match the CSS at $width px', (tester) async {
        await pumpAtWidth(
          tester,
          _Host<String>(
            initial: 'دائري شمالي',
            builder: (v, c) => AppTextFieldLayout(label: 'اسم المسار', value: v, onChanged: c),
          ),
          width: width,
        );

        final label = tester.widget<Text>(find.text('اسم المسار'));
        expect(label.style!.fontSize, 11);
        expect(label.style!.color, AppColors.label);
        // The box 7px under the label, its content inside the 1px border
        final boxTop = tester.getTopLeft(
          find.descendant(of: find.byType(AppTextFieldLayout), matching: find.byType(DecoratedBox)).first,
        );
        expect(boxTop.dy - tester.getBottomLeft(find.text('اسم المسار')).dy, closeTo(7, 0.5));
        expect(tester.getTopLeft(find.byType(TextField)).dy - boxTop.dy, 1);

        final box = _fieldBox(tester, AppTextFieldLayout).decoration as BoxDecoration;
        expect(box.color, AppColors.white);
        expect((box.border! as Border).top.color, AppColors.fieldBorder);
        expect(box.borderRadius, BorderRadius.circular(8));

        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.decoration!.contentPadding, const EdgeInsets.all(11));
        // `font:inherit` from the 11px label
        expect(field.style!.fontSize, 11);
        expect(field.style!.color, AppColors.fieldText);
      });
    }

    testWidgets('dense variant is 10px text with 9px padding, LTR code keeps its direction', (tester) async {
      await pumpAtWidth(
        tester,
        AppTextFieldLayout(value: 'A/1', onChanged: (_) {}, dense: true, textDirection: TextDirection.ltr),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.contentPadding, const EdgeInsets.all(9));
      expect(field.style!.fontSize, 10);
      expect(field.textDirection, TextDirection.ltr);
    });

    testWidgets('bare variant has no border', (tester) async {
      await pumpAtWidth(tester, AppTextFieldLayout(value: 'x', onChanged: (_) {}, style: AppTextFieldStyleEnum.bare));
      final box = _fieldBox(tester, AppTextFieldLayout).decoration as BoxDecoration;
      expect(box.border, isNull);
      expect(box.color, AppColors.transparent);
    });

    testWidgets('typing reports every change and respects max length', (tester) async {
      final changes = <String>[];
      await pumpAtWidth(
        tester,
        _Host<String>(
          initial: '',
          onCommit: changes.add,
          builder: (v, c) => AppTextFieldLayout(value: v, onChanged: c, maxLength: 5),
        ),
      );

      await tester.enterText(find.byType(TextField), 'abcdefgh');
      await tester.pump();
      expect(changes.last, 'abcde');
      expect(find.text('5/5'), findsNothing);
    });
  });

  group('field heights (padding + Chrome line + border)', () {
    // The browser on a computer is a desktop platform: no compact density may take height off
    for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
      testWidgets('13px 40, 11px in a label 38, dense 33 on ${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        await pumpAtWidth(
          tester,
          SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextFieldLayout(key: const Key('plain'), value: 'حلب', onChanged: (_) {}),
                AppTextFieldLayout(key: const Key('labelled'), label: 'خط العرض', value: '34.73', onChanged: (_) {}),
                AppTextFieldLayout(key: const Key('dense'), value: 'A/1', dense: true, onChanged: (_) {}),
                AppNumberFieldLayout(key: const Key('cell'), value: 36.205, fontSize: 11, onChanged: (_) {}),
              ],
            ),
          ),
        );

        double boxOf(Key key) =>
            tester.getSize(find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)).first).height;
        expect(boxOf(const Key('plain')), 40);
        expect(boxOf(const Key('labelled')), 38);
        expect(boxOf(const Key('dense')), 33);
        expect(boxOf(const Key('cell')), 38);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  });

  group('AppSelectLayout', () {
    const items = [AppSelectItem(value: 'aleppo', label: 'حلب'), AppSelectItem(value: 'damascus', label: 'دمشق')];

    testWidgets('shows the options and commits the selection', (tester) async {
      String? committed;
      await pumpAtWidth(
        tester,
        _Host<String>(
          initial: 'aleppo',
          onCommit: (v) => committed = v,
          builder: (v, c) =>
              AppSelectLayout<String>(value: v, items: items, onChanged: c, semanticsLabel: 'اختر المدينة'),
        ),
      );

      await tester.tap(find.text('حلب'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('دمشق').last);
      await tester.pumpAndSettle();

      expect(committed, 'damascus');
      expect(find.text('دمشق'), findsOneWidget);
    });

    testWidgets('opens from the keyboard', (tester) async {
      await pumpAtWidth(tester, AppSelectLayout<String>(value: 'aleppo', items: items, onChanged: (_) {}));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('دمشق'), findsWidgets);
    });

    testWidgets('bare variant is transparent, bold and 90px wide', (tester) async {
      await pumpAtWidth(
        tester,
        AppSelectLayout<String>(value: 'aleppo', items: items, onChanged: (_) {}, style: AppSelectStyleEnum.bare),
      );

      final container = tester.widget<Container>(
        find.descendant(of: find.byType(AppSelectLayout<String>), matching: find.byType(Container)).first,
      );
      expect(container.constraints!.maxWidth, 90);
      expect((container.decoration! as BoxDecoration).color, AppColors.transparent);
      expect(tester.widget<Text>(find.text('حلب')).style!.fontWeight, FontWeight.w600);
    });
  });

  group('AppNumberFieldLayout', () {
    Widget speedField(ValueChanged<double> onCommit) => _Host<double>(
      initial: 20,
      onCommit: onCommit,
      builder: (v, c) => AppNumberFieldLayout(value: v, onChanged: c, min: 1, max: 120),
    );

    testWidgets('500 commits and shows 120 at once', (tester) async {
      final commits = <double>[];
      await pumpAtWidth(tester, speedField(commits.add));

      await tester.enterText(find.byType(TextField), '500');
      await tester.pump();
      expect(commits.last, 120);
      expect(_text(tester), '120');
    });

    testWidgets('clearing commits clamp(0) and shows it', (tester) async {
      final commits = <double>[];
      await pumpAtWidth(tester, speedField(commits.add));

      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      expect(commits.last, 1);
      expect(_text(tester), '1');
    });

    testWidgets('a partial number is kept while typing', (tester) async {
      final commits = <double>[];
      await pumpAtWidth(tester, speedField(commits.add));

      await tester.enterText(find.byType(TextField), '36.');
      await tester.pump();
      expect(commits.last, 36);
      expect(_text(tester), '36.');

      await tester.enterText(find.byType(TextField), '1e');
      await tester.pump();
      expect(commits.last, 36, reason: 'NaN is never committed');
      expect(_text(tester), '1e');
    });

    testWidgets('Arrow Up / Down step the value', (tester) async {
      final commits = <double>[];
      await pumpAtWidth(tester, speedField(commits.add));

      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(commits.last, 21);
      expect(_text(tester), '21');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(commits.last, 19);
    });

    testWidgets('without bounds nothing is clamped', (tester) async {
      final commits = <double>[];
      await pumpAtWidth(
        tester,
        _Host<double>(
          initial: 3,
          onCommit: commits.add,
          builder: (v, c) => AppNumberFieldLayout(value: v, onChanged: c),
        ),
      );

      await tester.enterText(find.byType(TextField), '90');
      await tester.pump();
      expect(commits.last, 90);
    });

    group('clampsTyping: false (the transfer time)', () {
      Widget transferField(ValueChanged<double> onCommit, {double initial = 3}) => _Host<double>(
        initial: initial,
        onCommit: onCommit,
        builder: (v, c) => AppNumberFieldLayout(value: v, onChanged: c, min: 0, max: 60, clampsTyping: false),
      );

      testWidgets('a typed value out of range is kept as typed', (tester) async {
        final commits = <double>[];
        await pumpAtWidth(tester, transferField(commits.add));

        await tester.enterText(find.byType(TextField), '70');
        await tester.pump();
        expect(commits.last, 70);
        expect(_text(tester), '70');
      });

      testWidgets('clearing still commits 0 and shows it', (tester) async {
        final commits = <double>[];
        await pumpAtWidth(tester, transferField(commits.add));

        await tester.enterText(find.byType(TextField), '');
        await tester.pump();
        expect(commits.last, 0);
        expect(_text(tester), '0');
      });

      testWidgets('the arrows stay within min / max', (tester) async {
        final commits = <double>[];
        await pumpAtWidth(tester, transferField(commits.add, initial: 60));

        await tester.tap(find.byType(TextField));
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(commits, isEmpty, reason: 'already at the maximum');
        expect(_text(tester), '60');
      });
    });

    testWidgets('fontSize sets the text size of a field drawn without its label', (tester) async {
      await pumpAtWidth(
        tester,
        AppNumberFieldLayout(value: 36.205, onChanged: (_) {}, fontSize: 11, semanticsLabel: 'خط العرض'),
      );

      expect(tester.widget<TextField>(find.byType(TextField)).style!.fontSize, 11);
      expect(find.text('خط العرض'), findsNothing, reason: 'the label is drawn by the cell');
    });
  });
}
