@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app.dart';

import '../helpers/golden_helpers.dart';

/// The 5 screens at 650 / 1000 / 1200 / 1600 (specs/009-polish-and-parity/contracts/polish-ui.md §5), with the
/// demo data, settled motion and offline map tiles. Their look was checked against the running original first
/// (checklists/parity.md); a change of any pixel fails here until the baseline is deliberately updated.
const Map<String, String> _screens = {
  'dashboard': '/',
  'routes': '/routes',
  'editor': '/routes/edit',
  'cities': '/cities',
  'settings': '/settings',
};

void main() {
  setUpAll(loadGoldenFonts);
  tearDown(Get.reset);

  for (final MapEntry(key: name, value: path) in _screens.entries) {
    for (final width in kGoldenWidths) {
      testWidgets('$name at ${width.toInt()}', (tester) async {
        await pumpGolden(tester, path: path, width: width);
        await expectLater(find.byType(App), matchesGoldenFile(goldenFile(name, width)));
      });
    }
  }
}
