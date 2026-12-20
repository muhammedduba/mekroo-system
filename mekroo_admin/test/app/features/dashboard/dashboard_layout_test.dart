import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_count_up_text.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/views/dashboard_bar_chart_view.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/views/dashboard_chart_panel_view.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/views/dashboard_readiness_view.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';

import '../../../helpers/network_builders.dart';
import '../../../helpers/pump_app.dart';

/// The card holding [labelKey] (each card is wrapped in its entrance animation).
Finder _card(String labelKey) => find.ancestor(of: find.text(labelKey.tr), matching: find.byType(AppFadeSlideIn)).first;

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

List<Rect> _panels(WidgetTester tester) =>
    find.byType(DashboardChartPanelView).evaluate().map((e) => tester.getRect(find.byWidget(e.widget))).toList();

/// The fill fractions of the bars under the panel titled [titleKey], in order.
List<double> _fractions(WidgetTester tester, String titleKey) {
  final panel = find.ancestor(of: find.text(titleKey.tr), matching: find.byType(DashboardChartPanelView));
  return tester
      .widgetList<FractionallySizedBox>(find.descendant(of: panel, matching: find.byType(FractionallySizedBox)))
      .map((box) => box.widthFactor!)
      .toList();
}

Finder _donut() => find.byWidgetPredicate((widget) => widget is CustomPaint && widget.painter is DashboardDonutPainter);

double _donutShare(WidgetTester tester) =>
    (tester.widget<CustomPaint>(_donut()).painter! as DashboardDonutPainter).share;

Finder _legend() => find.ancestor(of: find.text(AppStrings.statusDraft.tr), matching: find.byType(IntrinsicWidth));

const _statLabels = [
  AppStrings.statRoutesLabel,
  AppStrings.statCitiesLabel,
  AppStrings.statPointsLabel,
  AppStrings.statActiveLabel,
];

void main() {
  tearDown(Get.reset);

  for (final width in kParityWidths) {
    final isMobile = width <= 650;
    final isTabletDown = width <= 1000;
    final isLaptopDown = width <= 1200;

    group('at $width px', () {
      testWidgets('the stat cards follow .stats', (tester) async {
        await pumpShellAt(tester, width: width);
        final cards = [for (final label in _statLabels) _rect(tester, _card(label))];
        final gap = isTabletDown ? 10.0 : 16.0;

        if (isMobile) {
          // Two rows of two, right to left
          expect(cards[0].top, cards[1].top);
          expect(cards[2].top, cards[3].top);
          expect(cards[2].top - cards[0].bottom, closeTo(gap, 0.01));
          expect(cards[0].right, cards[2].right);
          expect(cards[0].left - cards[1].right, closeTo(gap, 0.01));
        } else {
          for (var i = 1; i < 4; i++) {
            expect(cards[i].top, cards[0].top);
            expect(cards[i - 1].left - cards[i].right, closeTo(gap, 0.01));
            expect(cards[i].width, closeTo(cards[0].width, 0.01));
            expect(cards[i].height, cards[0].height);
          }
        }

        // Icon square: border 1 + padding 20 (14 at ≤1200) + half of 43
        final icon = tester.getCenter(
          find.descendant(of: _card(_statLabels[0]), matching: find.byIcon(LucideIcons.route)),
        );
        expect(cards[0].right - icon.dx, closeTo(1 + (isLaptopDown ? 14 : 20) + 21.5, 0.01));
        expect(
          tester
              .widget<Icon>(find.descendant(of: _card(_statLabels[0]), matching: find.byIcon(LucideIcons.route)))
              .size,
          21,
        );

        expect(tester.widget<Text>(find.text(AppStrings.statRoutesLabel.tr)).style!.fontSize, isTabletDown ? 9 : 10);
        final number = tester.widget<AppCountUpText>(find.byType(AppCountUpText).first);
        expect(number.style.fontSize, isTabletDown ? 23 : 25);
        expect(find.text(AppStrings.statRoutesCaption.tr), isLaptopDown ? findsNothing : findsOneWidget);

        // Demo values, in Western digits
        final values = tester.widgetList<AppCountUpText>(find.byType(AppCountUpText)).take(4).map((t) => t.value);
        expect(values, [2, 2, 11, 0]);
        expect(find.text('11', findRichText: true), findsOneWidget);
      });

      testWidgets('the charts follow .dashboard-grid and .chart-panel', (tester) async {
        await pumpShellAt(tester, width: width);
        final panels = _panels(tester);
        final padding = isLaptopDown ? 20.0 : 24.0;

        if (isTabletDown) {
          for (var i = 1; i < 4; i++) {
            expect(panels[i].left, panels[0].left);
            expect(panels[i].width, panels[0].width);
            expect(panels[i].top - panels[i - 1].bottom, closeTo(20, 0.01));
          }
        } else {
          for (final row in [(panels[0], panels[1]), (panels[2], panels[3])]) {
            expect(row.$1.right, greaterThan(row.$2.right));
            expect(row.$1.width / row.$2.width, closeTo(1.3, 0.0001));
            expect(row.$1.left - row.$2.right, closeTo(20, 0.01));
            expect(row.$1.top, row.$2.top);
            expect(row.$1.height, row.$2.height);
          }
          expect(panels[2].top - panels[0].bottom, closeTo(20, 0.01));
        }
        for (final panel in panels) {
          expect(panel.height, greaterThanOrEqualTo(310));
        }

        final title = _rect(tester, find.text(AppStrings.chartCitiesTitle.tr));
        expect(panels[0].right - title.right, closeTo(1 + padding, 0.01));
        expect(panels[0].top - title.top, closeTo(-(1 + padding), 0.01));

        // Donut 170 (145 at ≤1200), its gap to the legend, and the legend width
        final donut = _rect(tester, _donut());
        final legend = _rect(tester, _legend());
        expect(donut.width, closeTo(isLaptopDown ? 145 : 170, 0.01));
        expect(donut.height, closeTo(donut.width, 0.01));
        expect(donut.left - legend.right, closeTo(isTabletDown ? 45 : (isLaptopDown ? 15 : 35), 0.01));
        expect(legend.width, greaterThanOrEqualTo(isLaptopDown ? 90 : 110));

        // Bars: حلب full, دمشق empty; durations scaled to the longest route
        final stats = NetworkStatsModel.fromNetwork(NetworkDemoData.network);
        expect(_fractions(tester, AppStrings.chartCitiesTitle), [1.0, 0.0]);
        expect(_fractions(tester, AppStrings.chartDurationsTitle), stats.durations.map((d) => d.fraction).toList());

        // The bar list keeps its minimum height (130 at ≤1000)
        final list = _rect(
          tester,
          find.ancestor(of: find.text('حلب'), matching: find.byType(SingleChildScrollView)).first,
        );
        expect(list.height, greaterThanOrEqualTo(isTabletDown ? 130 : 160));

        // Name column 80 (durations 100), value column 28 (30), 15 apart
        final track = _rect(
          tester,
          find
              .descendant(
                of: find.ancestor(of: find.text('حلب'), matching: find.byType(Row)).first,
                matching: find.byType(FractionallySizedBox),
              )
              .first,
        );
        final row = _rect(tester, find.ancestor(of: find.text('حلب'), matching: find.byType(Row)).first);
        expect(row.right - track.right, closeTo(80 + 15, 0.01));
        expect(track.left - row.left, closeTo(15 + 28, 0.01));

        expect(find.text(AppStrings.chartCitiesCaption.trParams({'count': '2'})), findsOneWidget);
        expect(find.text(AppStrings.chartDurationsCaption.tr), findsOneWidget);
        expect(find.text(AppStrings.dashboardNote.tr), findsOneWidget);
        expect(find.text(AppStrings.chartReadinessEmpty.tr), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('an unsaved edit elsewhere is already counted', (tester) async {
    await pumpShellAt(tester);
    Get.find<WorkspaceController>().on(event: WorkspaceEvent.pointAdded(lat: 36.2, lng: 37.1));
    await tester.pumpAndSettle();

    expect(tester.widgetList<AppCountUpText>(find.byType(AppCountUpText)).elementAt(2).value, 12);
    expect(find.text('12', findRichText: true), findsOneWidget);
  });

  testWidgets('without routes: empty messages, 0%, and the bare 0 average', (tester) async {
    await pumpShellAt(tester, configure: (harness) => harness.repository.seed(testNetwork(const []), 1));

    expect(find.text(AppStrings.chartReadinessEmpty.tr), findsOneWidget);
    expect(find.text(AppStrings.chartDurationsEmpty.tr), findsOneWidget);
    expect(find.text('0%', findRichText: true), findsOneWidget);
    expect(find.text('0.0 كم', findRichText: true), findsOneWidget);
    expect(find.text('0 نقطة', findRichText: true), findsOneWidget);
    expect(find.text('0 مسار', findRichText: true), findsOneWidget);
    expect(_donutShare(tester), 0);

    // The durations message sits between the (empty) list and the caption: its 35 padding, then the
    // caption's 20 margin (the paragraph's 11 collapses into it), 1 border and 15 padding
    final message = cssTextRect(tester, find.text(AppStrings.chartDurationsEmpty.tr));
    final caption = cssTextRect(tester, find.text(AppStrings.chartDurationsCaption.tr));
    expect(caption.top - message.bottom, closeTo(35 + 20 + 1 + 15, 0.01));
  });

  group('overflow', () {
    testWidgets('360 px wide', (tester) async {
      await pumpShellAt(tester, width: 360);
      expect(tester.takeException(), isNull);
    });

    testWidgets('100-character names, a long code and a 6-digit duration', (tester) async {
      final longName = List.filled(25, 'حلب ').join().trim();
      await pumpShellAt(
        tester,
        width: 650,
        configure: (harness) => harness.repository.seed(
          testNetwork(
            [
              testLine('a', name: longName, code: 'ABCDEFGHIJKLMNOPQRST'),
              testLine('b', points: 2, spread: 40, speed: 1),
            ],
            cities: [
              CityModel(id: 'aleppo', name: longName, lat: 36.2, lng: 37.1),
              testDamascus,
            ],
          ),
          1,
        ),
      );
      expect(tester.takeException(), isNull);

      // A long name wraps inside its 80px column, like the original span
      final cityName = _rect(tester, find.text(longName).first);
      expect(cityName.width, lessThanOrEqualTo(80));
      expect(cityName.height, greaterThan(40));

      // The long value starts at the right of its 30px column and overflows to the left
      final durations = find.ancestor(
        of: find.text(AppStrings.chartDurationsTitle.tr),
        matching: find.byType(DashboardChartPanelView),
      );
      final value = find.descendant(of: durations, matching: find.byType(AppCountUpText)).first;
      final valueRect = _rect(tester, find.descendant(of: value, matching: find.byType(RichText)));
      final track = _rect(tester, find.descendant(of: durations, matching: find.byType(FractionallySizedBox)).first);
      expect(valueRect.width, greaterThan(30));
      expect(track.left - valueRect.right, closeTo(15, 0.01));
    });

    testWidgets('200 cities scroll inside a list capped at 400', (tester) async {
      await pumpShellAt(
        tester,
        configure: (harness) => harness.repository.seed(
          testNetwork(
            [testLine('a')],
            cities: [for (var i = 0; i < 200; i++) CityModel(id: 'c$i', name: 'مدينة $i', lat: 36, lng: 37)],
          ),
          1,
        ),
      );
      expect(tester.takeException(), isNull);

      final list = _rect(
        tester,
        find.ancestor(of: find.text('مدينة 0'), matching: find.byType(SingleChildScrollView)).first,
      );
      expect(list.height, 400);
      expect(find.byType(DashboardBarChartView), findsNWidgets(2));
    });

    testWidgets('8 routes: the durations show the 6 longest', (tester) async {
      await pumpShellAt(
        tester,
        configure: (harness) =>
            harness.repository.seed(testNetwork([for (var i = 1; i <= 8; i++) testLine('r$i', points: i + 1)]), 1),
      );

      expect(_fractions(tester, AppStrings.chartDurationsTitle).length, 6);
      expect(find.text('R1'), findsNothing);
      expect(find.text('R8'), findsOneWidget);
    });
  });
}
