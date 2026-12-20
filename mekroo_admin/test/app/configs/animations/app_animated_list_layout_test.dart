import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/animations/app_animated_list_layout.dart';

import '../../../helpers/pump_app.dart';

/// A 40px row named [id] (or [height] px).
Widget _row(String id, {double height = 40}) => SizedBox(key: ValueKey(id), height: height, child: Text(id));

/// Hosts the list and lets the test replace its children.
class _Host extends StatefulWidget {
  final List<Widget> children;

  const _Host(this.children);

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<Widget> children = widget.children;

  void set(List<Widget> value) => setState(() => children = value);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 200,
    child: Align(
      alignment: Alignment.topCenter,
      child: AppAnimatedListLayout(children: children),
    ),
  );
}

Future<_HostState> _pump(WidgetTester tester, List<Widget> children, {bool disableAnimations = false}) async {
  await pumpAtWidth(tester, _Host(children), disableAnimations: disableAnimations);
  await tester.pumpAndSettle();
  return tester.state<_HostState>(find.byType(_Host));
}

double _top(WidgetTester tester, String id) => tester.getTopLeft(find.text(id)).dy;

double _listHeight(WidgetTester tester) => tester.getSize(find.byType(AppAnimatedListLayout)).height;

void main() {
  testWidgets('first build: the children stack in order and stagger in', (tester) async {
    await pumpAtWidth(tester, _Host([_row('a'), _row('b'), _row('c')]));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();

    expect(_listHeight(tester), 120);
    expect(_top(tester, 'b') - _top(tester, 'a'), 40);
    expect(_top(tester, 'c') - _top(tester, 'b'), 40);
  });

  testWidgets('a new key grows in, a removed key shrinks out and leaves', (tester) async {
    final host = await _pump(tester, [_row('a'), _row('b')]);

    host.set([_row('a'), _row('b'), _row('c')]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_listHeight(tester), inExclusiveRange(80, 120));
    await tester.pumpAndSettle();
    expect(_listHeight(tester), 120);

    host.set([_row('a'), _row('c')]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('b'), findsOneWidget, reason: 'still shrinking');
    expect(_listHeight(tester), inExclusiveRange(80, 120));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsNothing);
    expect(_listHeight(tester), 80);
  });

  testWidgets('a reorder slides the children from where they were, with no jump', (tester) async {
    final host = await _pump(tester, [_row('a'), _row('b'), _row('c')]);
    final aBefore = _top(tester, 'a');
    final bBefore = _top(tester, 'b');

    host.set([_row('b'), _row('a'), _row('c')]);
    await tester.pump();
    // The first frame still draws them at their old places
    expect(_top(tester, 'a'), aBefore);
    expect(_top(tester, 'b'), bBefore);

    await tester.pump(const Duration(milliseconds: 100));
    expect(_top(tester, 'a'), inExclusiveRange(aBefore, aBefore + 40));
    expect(_top(tester, 'b'), inExclusiveRange(bBefore - 40, bBefore));

    await tester.pumpAndSettle();
    expect(_top(tester, 'a'), aBefore + 40);
    expect(_top(tester, 'b'), bBefore - 40);
  });

  testWidgets('a moved child keeps its state (text and focus)', (tester) async {
    final controller = TextEditingController(text: 'محفوظ');
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    Widget field() => SizedBox(
      key: const ValueKey('field'),
      height: 48,
      child: TextField(controller: controller, focusNode: focus),
    );

    final host = await _pump(tester, [_row('a'), field()]);
    focus.requestFocus();
    await tester.pump();
    final editable = tester.state(find.byType(EditableText));

    host.set([field(), _row('a')]);
    await tester.pumpAndSettle();

    expect(tester.state(find.byType(EditableText)), same(editable));
    expect(focus.hasFocus, isTrue);
    expect(find.text('محفوظ'), findsOneWidget);
  });

  testWidgets('a size change alone moves the next children at once, without a slide', (tester) async {
    final host = await _pump(tester, [_row('a'), _row('b')]);
    final bBefore = _top(tester, 'b');

    host.set([_row('a', height: 70), _row('b')]);
    await tester.pump();

    expect(_top(tester, 'b'), bBefore + 30);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a tap during a slide reaches the child where it is drawn', (tester) async {
    var tapped = 0;
    Widget button() => SizedBox(
      key: const ValueKey('button'),
      height: 40,
      child: GestureDetector(
        onTap: () => tapped++,
        child: const ColoredBox(key: ValueKey('green'), color: Color(0xFF00FF00)),
      ),
    );
    final host = await _pump(tester, [_row('a'), _row('b'), button()]);
    final drawnBefore = tester.getCenter(find.byKey(const ValueKey('green')));

    host.set([button(), _row('a'), _row('b')]);
    await tester.pump();
    await tester.tapAt(drawnBefore);
    expect(tapped, 1);
  });

  testWidgets('reduced motion: adds, removes and reorders at once', (tester) async {
    final host = await _pump(tester, [_row('a'), _row('b')], disableAnimations: true);
    final aBefore = _top(tester, 'a');

    host.set([_row('b'), _row('a'), _row('c')]);
    await tester.pump();
    expect(_top(tester, 'a'), aBefore + 40);
    expect(_listHeight(tester), 120);

    host.set([_row('a')]);
    await tester.pump();
    expect(find.text('b'), findsNothing);
    expect(_listHeight(tester), 40);
  });
}
