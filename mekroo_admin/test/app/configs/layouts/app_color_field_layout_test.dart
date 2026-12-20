import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/layouts/app_color_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../helpers/pump_app.dart';

const _color = Color(0xFF34A853);

/// The 35px field box (the pressable content).
Finder get _box => find.descendant(of: find.byType(AppColorFieldLayout), matching: find.byType(Container)).first;

/// The swatch: the decorated box filled with the colour.
Finder get _swatch =>
    find.byWidgetPredicate((widget) => widget is DecoratedBox && (widget.decoration as BoxDecoration).color == _color);

void main() {
  testWidgets('draws Chrome colour input: 35px box, 4px padding, 4×2 wrapper, swatch with a #777 border', (
    tester,
  ) async {
    await pumpAtWidth(
      tester,
      SizedBox(
        width: 160,
        child: AppColorFieldLayout(label: 'لون الخط', color: _color, onPick: (_) {}),
      ),
    );

    expect(find.text('لون الخط'), findsOneWidget);
    final box = tester.getRect(_box);
    expect(box.height, 35);
    expect(box.width, 160);

    // border 1 + padding 4 + wrapper (4 vertical, 2 horizontal)
    final swatch = tester.getRect(_swatch);
    expect(swatch.top - box.top, 9);
    expect(box.bottom - swatch.bottom, 9);
    expect(swatch.left - box.left, 7);
    expect(box.right - swatch.right, 7);
    expect(swatch.height, 17);

    final decoration = tester.widget<DecoratedBox>(_swatch).decoration as BoxDecoration;
    expect((decoration.border! as Border).top.color, AppColors.colorSwatchBorder);
    expect((decoration.border! as Border).top.width, 1);
  });

  testWidgets('a click gives the field box rectangle in page coordinates', (tester) async {
    final picks = <Rect>[];
    await pumpAtWidth(
      tester,
      SizedBox(
        width: 160,
        child: AppColorFieldLayout(label: 'لون الخط', color: _color, onPick: picks.add),
      ),
    );

    await tester.tap(_box);
    await tester.pump();

    expect(picks, [tester.getRect(_box)]);
  });

  testWidgets('Enter and Space on the focused field open the picker too', (tester) async {
    final picks = <Rect>[];
    await pumpAtWidth(
      tester,
      SizedBox(
        width: 160,
        child: AppColorFieldLayout(label: 'لون الخط', color: _color, onPick: picks.add),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(picks, hasLength(2));
  });

  testWidgets('is a button named by its label, with a pointer cursor', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpAtWidth(
      tester,
      SizedBox(
        width: 160,
        child: AppColorFieldLayout(label: 'لون الخط', color: _color, onPick: (_) {}),
      ),
    );

    expect(tester.getSemantics(_box), isSemantics(isButton: true, label: 'لون الخط', isEnabled: true));
    final cursor = tester.widget<MouseRegion>(
      find.descendant(of: find.byType(AppColorFieldLayout), matching: find.byType(MouseRegion)).first,
    );
    expect(cursor.cursor, SystemMouseCursors.click);
    semantics.dispose();
  });
}
