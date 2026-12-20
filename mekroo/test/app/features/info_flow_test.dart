import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo/app.dart';
import 'package:mekroo/app/core/services/app_bindings_services.dart';
import 'package:mekroo/app/features/home/map/design/page/home_map_page.dart';
import 'package:mekroo/app/features/info/details/design/page/info_details_page.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_controller.dart';
import 'package:mekroo/app/features/info/suggestion/design/page/info_suggestion_page.dart';
import 'package:mekroo/app/routes/app_pages.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/fake_maplibre_platform.dart';

void main() {
  setUp(() {
    AppBindingsServices().dependencies();
    PackageInfo.setMockInitialValues(
      appName: 'Mekroo',
      packageName: 'com.example.mekroo',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });
  tearDown(Get.reset);

  testWidgets('Details sheet opens from the map, the suggestion sheet sends and closes back to the map',
      (tester) async {
    FakeMapLibrePlatform.install();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const App());
    Get.find<AppPages>().replaceAll([const HomeMapRoute()]);
    await tester.pumpAndSettle();

    // Details sheet over the map
    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(InfoDetailsPage), findsOneWidget);
    expect(find.byType(HomeMapPage), findsOneWidget, reason: 'The map stays under the sheet');
    expect(find.text('تفاصيل'), findsOneWidget);
    expect(find.text('النسخة الاولى التجريبية v1.0'), findsOneWidget);
    for (final action in ['ارسال اقتراح', 'تحميل الخرائط بدون انترنت', 'تقييم التطبيق على المتجر', 'مشاركة التطبيق']) {
      expect(find.text(action), findsOneWidget);
    }

    // Not ready yet: a short "coming soon" toast
    await tester.tap(find.text('مشاركة التطبيق'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('قريباً'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Suggestion sheet, stacked over the details
    await tester.tap(find.text('ارسال اقتراح'));
    await tester.pumpAndSettle();
    expect(find.byType(InfoSuggestionPage), findsOneWidget);
    expect(find.byType(InfoDetailsPage), findsOneWidget, reason: 'The details sheet stays behind');

    final suggestion = Get.find<InfoSuggestionController>();
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(4));

    await tester.enterText(fields.at(0), 'محمد');
    await tester.enterText(fields.at(1), 'mohammad@');
    await tester.pump();
    expect(find.text('البريد الالكتروني غير صالح'), findsOneWidget);

    await tester.enterText(fields.at(1), 'mohammad@example.com');
    await tester.enterText(fields.at(2), 'خط جديد');
    await tester.pump();
    expect(find.text('البريد الالكتروني غير صالح'), findsNothing);
    expect(suggestion.state.value.canSend, isFalse, reason: 'The message is still empty');

    await tester.enterText(fields.at(3), 'أقترح إضافة خط يصل الجامعة بالقلعة');
    await tester.pump();
    expect(suggestion.state.value.canSend, isTrue);

    // Send: success toast, every sheet closes
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('تم ارسال اقتراحك، شكراً لك'), findsOneWidget);
    expect(find.byType(InfoSuggestionPage), findsNothing);
    expect(find.byType(InfoDetailsPage), findsNothing);
    expect(find.byType(HomeMapPage), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
