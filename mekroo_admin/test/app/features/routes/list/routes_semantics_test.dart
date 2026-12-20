import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

import '../../../../helpers/pump_app.dart';

/// Every node label of the semantics tree.
List<SemanticsNode> _nodes(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return nodes;
}

void main() {
  tearDown(Get.reset);

  testWidgets('the city select is named "اختر المدينة"', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/routes');

    expect(_nodes(tester).where((node) => node.label.contains(AppStrings.chooseCity.tr)), isNotEmpty);
    semantics.dispose();
  });

  testWidgets('route cards are buttons that read their texts, the selected one says so', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/routes');

    final cards = _nodes(tester).where((node) => node.flagsCollection.isButton && node.label.contains('A/'));
    final selected = cards.firstWhere((node) => node.label.contains('دائري شمالي'));
    final other = cards.firstWhere((node) => node.label.contains('باص القلعة'));

    expect(selected.flagsCollection.isSelected, Tristate.isTrue);
    expect(other.flagsCollection.isSelected, Tristate.isFalse);
    expect(selected.label, contains(AppStrings.pointsCount.trParams({'count': '7'})));
    expect(selected.label, contains(AppStrings.statusDraft.tr));
    semantics.dispose();
  });

  testWidgets('the new-route modal is a named route with a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/routes');

    await tester.tap(find.text(AppStrings.newRoute.tr));
    await tester.pumpAndSettle();

    final dialog = _nodes(tester).where(
      (node) =>
          node.flagsCollection.scopesRoute &&
          node.flagsCollection.namesRoute &&
          node.label == AppStrings.addRouteTitle.tr,
    );
    expect(dialog, isNotEmpty);
    expect(
      tester.getSemantics(find.text(AppStrings.addRouteTitle.tr)),
      isSemantics(isHeader: true, label: AppStrings.addRouteTitle.tr),
    );
    semantics.dispose();
  });
}
