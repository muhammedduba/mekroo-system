import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';

import '../../../helpers/pump_app.dart';

/// The lines read by assistive technology, node by node (a node joins its merged texts with new lines).
List<List<String>> _nodes(WidgetTester tester) {
  final nodes = <List<String>>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) nodes.add(node.label.split(_newLine));
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return nodes;
}

const _newLine = '\n';

/// Whether one node reads [lines] one after another.
bool _reads(WidgetTester tester, List<String> lines) => _nodes(tester).any((node) {
  for (var i = 0; i + lines.length <= node.length; i++) {
    if (node.sublist(i, i + lines.length).join(_newLine) == lines.join(_newLine)) return true;
  }
  return false;
});

void main() {
  tearDown(Get.reset);

  testWidgets('each chart is one image labelled like the original aria-label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester);
    final stats = NetworkStatsModel.fromNetwork(NetworkDemoData.network);

    final durations = stats.durations.map((d) => '${d.name}: ${d.minutes} دقيقة').join('، ');
    for (final label in ['حلب: 2 مسارات، دمشق: 0 مسارات', '0 مسارات نشطة و2 مسودات', durations]) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node, isSemantics(label: label, isImage: true));
    }

    // The parts inside an image are not announced on their own
    expect(find.bySemanticsLabel('حلب'), findsNothing);
    expect(find.bySemanticsLabel(AppStrings.donutLabel.tr), findsNothing);
    expect(find.bySemanticsLabel('A/1'), findsNothing);
    semantics.dispose();
  });

  testWidgets('legend, captions and note stay readable; panel titles are headings', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester);

    // Each card and panel is its own group, read in the original order
    expect(_reads(tester, [AppStrings.statRoutesLabel.tr, '2', AppStrings.statRoutesCaption.tr]), isTrue);
    expect(_reads(tester, [AppStrings.statusActive.tr, '0', AppStrings.statusDraft.tr, '2']), isTrue);
    expect(
      _reads(tester, [
        AppStrings.chartCitiesCaption.trParams({'count': '2'}),
      ]),
      isTrue,
    );
    expect(_reads(tester, [AppStrings.dashboardNote.tr]), isTrue);
    expect(_reads(tester, [AppStrings.openRoutes.tr]), isTrue);
    // A button label is read once
    expect(_nodes(tester).where((node) => node.contains(AppStrings.openRoutes.tr)).single, [AppStrings.openRoutes.tr]);

    for (final key in [
      AppStrings.chartCitiesTitle,
      AppStrings.chartReadinessTitle,
      AppStrings.chartDurationsTitle,
      AppStrings.overviewTitle,
    ]) {
      expect(tester.getSemantics(find.text(key.tr)), isSemantics(label: key.tr, isHeader: true));
    }
    semantics.dispose();
  });

  testWidgets('numbers read their final value while they count up', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpShellAt(tester, path: '/cities');

    // Open the dashboard for the first time, then read in the middle of its entrance
    await tester.tap(find.text(AppStrings.navDashboard.tr).first);
    await tester.pump();
    // Every panel is visible (the semantics tree follows one frame later), while the numbers still count
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 16));
    final shown = tester.widgetList<RichText>(find.byType(RichText)).map((t) => t.text.toPlainText());
    expect(shown, isNot(contains('13.2 ${AppStrings.unitKm.tr}')));

    expect(_reads(tester, [AppStrings.statPointsLabel.tr, '11']), isTrue);
    expect(_reads(tester, [AppStrings.overviewTotalLength.tr, '13.2 ${AppStrings.unitKm.tr}']), isTrue);
    expect(_reads(tester, [AppStrings.overviewAveragePoints.tr, '5.5 ${AppStrings.unitPoint.tr}']), isTrue);
    await tester.pumpAndSettle();
    semantics.dispose();
  });
}
