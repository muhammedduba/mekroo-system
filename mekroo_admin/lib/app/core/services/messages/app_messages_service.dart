import 'package:mekroo_admin/app/configs/utils/show_alert_dialog.dart';
import 'package:mekroo_admin/app/configs/utils/toasts/messages_toasts.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

/// Messages shown to the admin from app-wide logic: the original toast and the `confirm()` question.
///
/// Controllers depend on this service instead of calling the UI helpers, so they need no
/// `BuildContext` and stay testable.
abstract class AppMessagesService {
  void toast(String message);

  /// True only when the admin confirms.
  Future<bool> confirm(String question);
}

/// Real messages: the 001 toast, and the in-app confirmation dialog shown on the router's navigator.
class AppMessagesServiceImpl implements AppMessagesService {
  AppMessagesServiceImpl(this._router);

  final AppPages _router;

  @override
  void toast(String message) => showToast(message);

  @override
  Future<bool> confirm(String question) async {
    final context = _router.navigatorKey.currentContext;
    if (context == null) return false;

    return showAlertDialog(context: context, title: question);
  }
}
