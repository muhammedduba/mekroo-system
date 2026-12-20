import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/views/dashboard_chart_panel_view.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/views/dashboard_readiness_view.dart';

import '../../../helpers/network_builders.dart';
import '../../../helpers/pump_app.dart';

/// Every number on screen, as drawn this frame.
Iterable<String> _drawn(WidgetTester tester) =>
    tester.widgetList<RichText>(find.byType(RichText)).map((text) => text.text.toPlainText());

/// The drawn number of the stat card labelled [labelKey].
String _stat(WidgetTester tester, String labelKey) {
  final card = find.ancestor(of: find.text(labelKey.tr), matching: find.byType(AppFadeSlideIn)).first;
  return tester
      .widgetList<RichText>(find.descendant(of: card, matching: find.byType(RichText)))
      .map((text) => text.text.toPlainText())
      .firstWhere((text) => int.tryParse(text) != null);
}

double _cityBar(WidgetTester tester) {
  final panel = find.ancestor(
    of: find.text(AppStrings.chartCitiesTitle.tr),
    matching: find.byType(DashboardChartPanelView),
  );
  return tester
      .widget<FractionallySizedBox>(find.descendant(of: panel, matching: find.byType(FractionallySizedBox)).first)
      .widthFactor!;
}

double _donutShare(WidgetTester tester) =>
    (tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate((widget) => widget is CustomPaint && widget.painter is DashboardDonutPainter),
                )
                .painter!
            as DashboardDonutPainter)
        .share;

/// The entrance fade of the stat card labelled [labelKey].
double _cardOpacity(WidgetTester tester, String labelKey) {
  final card = find.ancestor(of: find.text(labelKey.tr), matching: find.byType(AppFadeSlideIn)).first;
  return tester
      .widget<FadeTransition>(find.descendant(of: card, matching: find.byType(FadeTransition)).first)
      .opacity
      .value;
}

/// The drawn total length, without its unit.
String _km(WidgetTester tester) {
  final unit = ' ${AppStrings.unitKm.tr}';
  return _drawn(tester).firstWhere((text) => text.endsWith(unit)).replaceAll(unit, '');
}

/// Leaves the dashboard and comes back, so the entrance starts again.
/// Opens the dashboard for the first time from another screen, so its entrance runs with the data loaded (a
/// screen shown before stays alive and does not enter again).
Future<void> _reopen(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.navDashboard.tr).first);
  await tester.pump();
}

/// Half the routes active, so the donut has something to sweep.
void _halfActive(ShellHarness harness) =>
    harness.repository.seed(testNetwork([testLine('a', status: RouteStatusEnum.active), testLine('b', points: 6)]), 1);

void main() {
  tearDown(Get.reset);

  testWidgets('the entrance counts, grows and sweeps, then lands exactly on the values', (tester) async {
    await pumpShellAt(tester, path: '/cities', configure: _halfActive);
    await _reopen(tester);

    // Browser-like 16 ms frames, so each staggered card starts on its own frame
    for (var elapsed = 0; elapsed < 150; elapsed += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(int.parse(_stat(tester, AppStrings.statPointsLabel)), inExclusiveRange(0, 8));
    expect(_cityBar(tester), inExclusiveRange(0, 1));
    expect(_donutShare(tester), inExclusiveRange(0, 0.5));

    // The cards come in one after another: the last one is still behind the first
    expect(
      _cardOpacity(tester, AppStrings.statRoutesLabel),
      greaterThan(_cardOpacity(tester, AppStrings.statActiveLabel)),
    );

    await tester.pump(const Duration(seconds: 1));
    expect(_stat(tester, AppStrings.statPointsLabel), '8');
    expect(_cityBar(tester), 1);
    expect(_donutShare(tester), 0.5);
    expect(_drawn(tester), contains('50%'));
    await tester.pumpAndSettle();
  });

  testWidgets('with reduced motion the final values show on the first frame', (tester) async {
    await pumpShellAt(tester, path: '/cities', disableAnimations: true, configure: _halfActive);
    await _reopen(tester);

    expect(_stat(tester, AppStrings.statPointsLabel), '8');
    expect(_cityBar(tester), 1);
    expect(_donutShare(tester), 0.5);
    await tester.pumpAndSettle();
  });

  testWidgets('a data change moves values from old to new, with no new entrance', (tester) async {
    await pumpShellAt(tester);
    final workspace = Get.find<WorkspaceController>();
    final before = double.parse(_km(tester));

    // A far point on the selected demo route adds tens of km
    workspace.on(event: WorkspaceEvent.pointAdded(lat: 36.6, lng: 37.6));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    final after = NetworkStatsModel.fromNetwork(workspace.state.value.data).totalKm;
    expect(double.parse(_km(tester)), inExclusiveRange(before, after));
    for (final label in [AppStrings.statRoutesLabel, AppStrings.statPointsLabel]) {
      expect(_cardOpacity(tester, label), 1);
    }

    await tester.pump(const Duration(seconds: 1));
    expect(_km(tester), after.toStringAsFixed(1));
    expect(_stat(tester, AppStrings.statPointsLabel), '12');
  });

  testWidgets('leaving during the entrance stops cleanly', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    await _reopen(tester);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text(AppStrings.navSettings.tr));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
