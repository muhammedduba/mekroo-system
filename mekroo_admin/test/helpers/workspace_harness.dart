import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_fake_repository.dart';

import 'fake_download_service.dart';
import 'fake_messages_service.dart';

/// Registers the Arabic catalogue so `.tr` / `.trParams` resolve in unit tests.
void setUpArabic() {
  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = AppTranslations.fallbackLocale;
  });
}

/// A workspace wired to the demo data source (no latency), recording toasts, confirmations and downloads.
class WorkspaceHarness {
  final repository = NetworkFakeRepository(latency: Duration.zero);
  final messages = FakeMessagesService();
  final downloads = FakeDownloadService();
  int _ids = 0;

  late final controller = WorkspaceController(repository, messages, downloads, newId: () => 'new${++_ids}');

  WorkspaceState get state => controller.state.value;

  RouteLineModel route(String id) => state.data.routes.firstWhere((route) => route.id == id);

  /// Dispatches [event] and lets its async work (data source, confirmation) finish.
  Future<void> on(WorkspaceEvent event) async {
    controller.on(event: event);
    await pumpEventQueue();
  }

  /// Loads like the app start (`useEffect` fetch).
  Future<void> load() => on(WorkspaceEvent.started());
}
