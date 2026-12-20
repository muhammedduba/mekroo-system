import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../../helpers/pump_app.dart';

/// The Tab order of every screen (specs/009-polish-and-parity/contracts/polish-ui.md §2), measured by
/// pressing Tab in the running original: its document order. Each stop is named by its accessible
/// label, or by its value for fields that have no label (the original's `aria-label`s live in the
/// semantics value of our fields).
const List<String> _frame = [
  'مكــروو لوحة التحكم',
  'الرئيسية',
  'المسارات',
  'المدن',
  'إعدادات الرحلات',
  'عرض تصميم التطبيق',
  'تصدير البيانات',
  'حفظ التغييرات',
];

/// A code in a right-to-left line, as the card reads it: wrapped in left-to-right embedding marks.
String _ltr(String code) => '${String.fromCharCode(0x202A)}$code${String.fromCharCode(0x202C)}';

const List<String> _mapStops = ['تكبير', 'تصغير', 'توسيط المدينة', '© OpenStreetMap contributors', 'معاينة'];

/// One `.point` card: name, delete, the arrows that apply, the disclosure summary.
List<String> _point(String name, {required bool isFirst, required bool isLast}) => [
  name,
  'حذف النقطة',
  if (!isLast) 'تحريك لأعلى',
  if (!isFirst) 'تحريك لأسفل',
  'الإحداثيات ومدة التوقف',
];

/// A/1 from `nodes[0]` (drawn at the bottom) upward, like the original's DOM.
const List<String> _a1Nodes = [
  'ساحة الجامعة',
  'أدونيس',
  'الفيض',
  'بستان القصر',
  'الجلوم',
  'ساحة سعدالله',
  'مشفى الرازي',
];

final Map<String, List<String>> _expected = {
  '/': [..._frame, 'استعراض المسارات'],
  '/routes': [
    ..._frame,
    'اختر المدينة حلب',
    'ابحث عن اسم أو رمز المسار…',
    'مسار جديد',
    'دائري شمالي 7 نقاط 29 دقيقة تقريبًا ${_ltr('A/1')} مسودة',
    'باص القلعة 4 نقاط 19 دقيقة تقريبًا ${_ltr('A/6')} مسودة',
    ..._mapStops,
    'تعديل المسار',
  ],
  '/routes/edit': [
    ..._frame,
    'العودة إلى عرض المسارات',
    ..._mapStops,
    'حذف المسار',
    'دائري شمالي',
    'A/1',
    'لون الخط',
    'الحالة مسودة',
    '20',
    'إضافة نقطة',
    for (var i = 0; i < _a1Nodes.length; i++) ..._point(_a1Nodes[i], isFirst: i == 0, isLast: i == _a1Nodes.length - 1),
  ],
  '/cities': [
    ..._frame,
    'إضافة مدينة',
    ...['حلب', '36.205', '37.138', 'عرض المسارات', 'حذف المدينة'],
    ...['دمشق', '33.5138', '36.2765', 'عرض المسارات', 'حذف المدينة'],
  ],
  '/settings': [..._frame, '3', 'تصدير شبكة المسارات'],
};

/// The accessible name of the focused control: the first label, value or hint up its render tree.
String _focusedName() {
  final node = FocusManager.instance.primaryFocus;
  RenderObject? render = node?.context?.findRenderObject();
  while (render != null) {
    final data = render.debugSemantics;
    if (data != null) {
      final parts = [data.label, data.value, data.hint].where((text) => text.isNotEmpty);
      if (parts.isNotEmpty) return parts.join(' ').replaceAll('\n', ' ');
    }
    render = render.parent;
  }
  return '<${node?.context?.widget.runtimeType}>';
}

Future<List<String>> _tabThrough(WidgetTester tester, int count, {bool backwards = false}) async {
  final names = <String>[];
  for (var i = 0; i < count; i++) {
    if (backwards) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    if (backwards) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    names.add(_focusedName());
  }
  return names;
}

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  for (final width in [1550.0, 650.0]) {
    for (final MapEntry(key: path, value: expected) in _expected.entries) {
      testWidgets('$path at $width: Tab visits the original order, Shift+Tab reverses it', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpShellAt(tester, path: path, width: width, height: 1200);

        // At ≤650 the sidebar is `display:none`: its 6 stops are not in the order
        final stops = width <= 650 ? expected.skip(6).toList() : expected;
        expect(await _tabThrough(tester, stops.length), stops);
        // From the last stop, Shift+Tab walks back to the first
        expect(await _tabThrough(tester, stops.length - 1, backwards: true), stops.reversed.skip(1).toList());
        semantics.dispose();
      });
    }
  }
}
