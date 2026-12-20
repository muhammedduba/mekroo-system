import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/layouts/app_controller_scope_layout.dart';

class _CountingController extends GetxController {
  static int created = 0;
  static int closed = 0;

  _CountingController() {
    created++;
  }

  @override
  void onClose() {
    closed++;
    super.onClose();
  }
}

void main() {
  setUp(() {
    _CountingController.created = 0;
    _CountingController.closed = 0;
    Get.lazyPut<_CountingController>(() => _CountingController(), fenix: true);
  });
  tearDown(Get.reset);

  Future<void> push(WidgetTester tester) async {
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AppControllerScopeLayout<_CountingController>(onInit: (_) {}, child: const Text('page')),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the controller is deleted with its page and recreated when it opens again', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));

    await push(tester);
    expect(_CountingController.created, 1);
    expect(Get.isRegistered<_CountingController>(), isTrue);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(_CountingController.closed, 1);

    await push(tester);
    expect(_CountingController.created, 2, reason: 'a fresh controller for the reopened page');
  });
}
