import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

import '../../../../helpers/network_builders.dart';
import '../../../../helpers/pump_app.dart';

/// Every node of the semantics tree.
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

Iterable<SemanticsNode> _named(WidgetTester tester, String label) =>
    _nodes(tester).where((node) => node.label == label);

void main() {
  tearDown(Get.reset);

  testWidgets('the route fields are named by their labels', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/routes/edit', height: 2400);

    for (final label in [AppStrings.routeName.tr, AppStrings.routeCode.tr, AppStrings.routeSpeed.tr]) {
      expect(_named(tester, label).where((node) => node.flagsCollection.isTextField), isNotEmpty, reason: label);
    }
    // The select reads its label with the chosen option
    expect(
      _nodes(tester).where(
        (node) => node.label.contains(AppStrings.routeStatus.tr) && node.label.contains(AppStrings.statusDraft.tr),
      ),
      isNotEmpty,
    );
    expect(_named(tester, AppStrings.routeColor.tr).where((node) => node.flagsCollection.isButton), hasLength(1));
    semantics.dispose();
  });

  testWidgets('each point: a named name field, delete, the arrows (disabled at the ends) and the disclosure', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/routes/edit', height: 2400);

    expect(_named(tester, AppStrings.pointName.tr).where((node) => node.flagsCollection.isTextField), hasLength(7));
    expect(_named(tester, AppStrings.deletePoint.tr).where((node) => node.flagsCollection.isButton), hasLength(7));
    expect(_named(tester, AppStrings.deleteRoute.tr).where((node) => node.flagsCollection.isButton), hasLength(1));

    final ups = _named(tester, AppStrings.moveUp.tr).toList();
    final downs = _named(tester, AppStrings.moveDown.tr).toList();
    expect(ups, hasLength(7));
    expect(ups.where((node) => node.flagsCollection.isEnabled == Tristate.isFalse), hasLength(1));
    expect(downs.where((node) => node.flagsCollection.isEnabled == Tristate.isFalse), hasLength(1));

    final disclosures = _named(tester, AppStrings.coordinatesAndStop.tr).toList();
    expect(disclosures, hasLength(7));
    expect(disclosures.every((node) => node.flagsCollection.isButton), isTrue);
    expect(disclosures.every((node) => node.flagsCollection.isExpanded == Tristate.isFalse), isTrue);
    semantics.dispose();
  });

  testWidgets('without a route, the empty state is read and no form is offered', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      // The only route is in another city: the current city has none
      configure: (harness) => harness.repository.seed(testNetwork([testLine('d1', cityId: 'damascus')]), 1),
    );

    expect(_nodes(tester).where((node) => node.label.contains(AppStrings.selectRouteEmpty.tr)), isNotEmpty);
    expect(_named(tester, AppStrings.deleteRoute.tr), isEmpty);
    semantics.dispose();
  });
}
