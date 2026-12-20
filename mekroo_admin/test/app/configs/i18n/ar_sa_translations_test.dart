import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/configs/i18n/translations/ar_sa_translations.dart';

import '../../../helpers/reference_reader.dart';

void main() {
  /// Arabic words with the punctuation the original uses inside texts.
  final arabicRun = RegExp(r'[؀-ۿ][؀-ۿ ،؛…\.\-:/()—•·%]*');
  final param = RegExp(r'@\w+');

  /// Demo network data (city and stop names) is data, not UI text: it lives in the fake repository.
  String withoutDemoData(String source) =>
      source.replaceFirst(RegExp(r'const demo: Data = .*?;\nfunction km', dotAll: true), '');

  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = AppTranslations.fallbackLocale;
  });

  test('every Arabic text of page.tsx and layout.tsx is in the ar_SA catalogue', () {
    final sources = withoutDemoData(ReferenceReader.pageTsx) + ReferenceReader.layoutTsx;
    final values = arSA.values.map((value) => value.replaceAll(param, '')).toList();

    final missing = <String>{
      for (final match in arabicRun.allMatches(sources))
        if (!values.any((value) => value.contains(match.group(0)!.trim()))) match.group(0)!.trim(),
    };

    expect(missing, isEmpty, reason: 'texts of the original missing from arSA');
  });

  test('AppStrings keys and the ar_SA map are the same set', () {
    final declared = RegExp(r"static const String (\w+) = '(\w+)';")
        .allMatches(ReferenceReader.project('lib/app/configs/constant/app_strings.dart'))
        .map((m) {
          expect(m.group(1), m.group(2), reason: 'key value must repeat the key name');
          return m.group(2)!;
        })
        .toSet();

    expect(declared.difference(arSA.keys.toSet()), isEmpty, reason: 'keys without a translation');
    expect(arSA.keys.toSet().difference(declared), isEmpty, reason: 'translations without a key');
  });

  test('non-Arabic texts of the original are keys too', () {
    expect(arSA.values, containsAll(['MEKROO NETWORK', '9:41', '%', '© OpenStreetMap contributors', 'A/2']));
  });

  test('dynamic texts render exactly like the original template literals', () {
    String t(String key, Map<String, String> params) => key.trParams(params);

    expect(t(AppStrings.routesCount, {'count': '2'}), '2 مسارات');
    expect(t(AppStrings.listHeading, {'city': 'حلب'}), 'مسارات حلب');
    expect(t(AppStrings.pointsCount, {'count': '7'}), '7 نقاط');
    expect(t(AppStrings.minutesApprox, {'minutes': '32'}), '32 دقيقة تقريبًا');
    expect(t(AppStrings.minutes, {'minutes': '32'}), '32 دقيقة');
    expect(t(AppStrings.km, {'km': '6.1'}), '6.1 كم');
    expect(t(AppStrings.mapBottomMeta, {'code': 'A/1', 'count': '7'}), 'A/1 · 7 نقاط');
    expect(t(AppStrings.newPointName, {'n': '8'}), 'نقطة 8');
    expect(t(AppStrings.pinDragHint, {'name': 'الفيض'}), 'الفيض — اسحب لتعديل الموقع');
    expect(t(AppStrings.chartCitiesAria, {'name': 'حلب', 'count': '2'}), 'حلب: 2 مسارات');
    expect(t(AppStrings.chartDurationsAria, {'name': 'دائري شمالي', 'minutes': '32'}), 'دائري شمالي: 32 دقيقة');
    expect(t(AppStrings.donutAria, {'active': '0', 'draft': '2'}), '0 مسارات نشطة و2 مسودات');
    expect(t(AppStrings.chartCitiesCaption, {'count': '2'}), 'إجمالي المدن: 2 • جميع حالات المسارات');
    expect(t(AppStrings.previewSummary, {'minutes': '32', 'km': '6.1'}), '32 دقيقة تقريبًا · 6.1 كم');
    expect(AppStrings.chartAriaSeparator.tr, '، ');
  });

  test('the locale is Arabic (Saudi Arabia) only', () {
    expect(AppTranslations.supportedLocales, [const Locale('ar', 'SA')]);
    expect(AppTranslations().keys.keys, ['ar_SA']);
  });
}
