import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';

import '../../../helpers/pump_app.dart';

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

/// The [TextField] focus node under the field named [label], in row [index].
FocusNode _focusOf(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(find.descendant(of: field, matching: find.byType(TextField))).focusNode!;

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  testWidgets('the cities table: a table of rows with column headers and cells', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/cities');

    final tables = _nodes(tester).where((node) => node.role == SemanticsRole.table).toList();
    expect(tables, hasLength(1));
    final rows = <SemanticsNode>[];
    tables.single.visitChildren((row) {
      rows.add(row);
      return true;
    });
    expect(rows.map((row) => row.role), everyElement(SemanticsRole.row));
    expect(rows, hasLength(3), reason: 'the header and 2 cities');

    final headers = _nodes(tester).where((node) => node.role == SemanticsRole.columnHeader).toList();
    expect(headers.map((node) => node.label), [
      AppStrings.columnCity.tr,
      AppStrings.columnRoutes.tr,
      AppStrings.columnCenter.tr,
      AppStrings.columnManage.tr,
    ]);
    expect(_nodes(tester).where((node) => node.role == SemanticsRole.cell), hasLength(8));
    semantics.dispose();
  });

  testWidgets('every control of a row is named', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/cities');

    for (final label in [AppStrings.cityName.tr, AppStrings.latitude.tr, AppStrings.longitude.tr]) {
      expect(_named(tester, label).where((node) => node.flagsCollection.isTextField), hasLength(2), reason: label);
    }
    expect(_named(tester, AppStrings.viewRoutes.tr).where((node) => node.flagsCollection.isButton), hasLength(2));
    expect(_named(tester, AppStrings.deleteCity.tr).where((node) => node.flagsCollection.isButton), hasLength(2));
    expect(_named(tester, AppStrings.addCity.tr).where((node) => node.flagsCollection.isButton), hasLength(1));
    // The label texts are not read a second time
    expect(_named(tester, AppStrings.latitude.tr).where((node) => !node.flagsCollection.isTextField), isEmpty);
    semantics.dispose();
  });

  testWidgets('Tab follows the reading order: row by row, right to left', (tester) async {
    await pumpShellAt(tester, path: '/cities');

    final names = find.byWidgetPredicate((w) => w is AppTextFieldLayout && w.semanticsLabel == AppStrings.cityName.tr);
    Finder coordinate(String label) =>
        find.byWidgetPredicate((w) => w is AppNumberFieldLayout && w.semanticsLabel == label);

    _focusOf(tester, names.first).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focusOf(tester, coordinate(AppStrings.latitude.tr).first).hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focusOf(tester, coordinate(AppStrings.longitude.tr).first).hasFocus, isTrue);

    // "عرض المسارات", "حذف المدينة", then the next row
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focusOf(tester, names.at(1)).hasFocus, isTrue);
  });

  testWidgets('the city modal is a named dialog with named fields', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/cities');
    await tester.tap(find.text(AppStrings.addCity.tr));
    await tester.pumpAndSettle();

    expect(_named(tester, AppStrings.addCity.tr).where((node) => node.flagsCollection.scopesRoute), hasLength(1));
    for (final label in [AppStrings.cityName.tr, AppStrings.latitude.tr, AppStrings.longitude.tr]) {
      expect(_named(tester, label).where((node) => node.flagsCollection.isTextField), isNotEmpty, reason: label);
    }
    expect(_named(tester, AppStrings.createCity.tr).where((node) => node.flagsCollection.isButton), hasLength(1));
    semantics.dispose();
  });

  testWidgets('settings: the transfer field and the export are named, the titles are headings', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/settings');

    expect(_named(tester, AppStrings.transferLabel.tr).where((node) => node.flagsCollection.isTextField), hasLength(1));
    expect(_named(tester, AppStrings.exportNetwork.tr).where((node) => node.flagsCollection.isButton), hasLength(1));
    for (final title in [AppStrings.transferTitle.tr, AppStrings.infoTitle.tr, AppStrings.mobileTitle.tr]) {
      expect(_named(tester, title).where((node) => node.flagsCollection.isHeader), hasLength(1), reason: title);
    }
    semantics.dispose();
  });
}
