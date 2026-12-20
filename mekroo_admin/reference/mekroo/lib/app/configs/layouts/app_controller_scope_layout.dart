import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Ties the lifetime of a feature controller to its route.
///
/// Feature controllers are registered lazily (`fenix: true`) in
/// `AppBindingsServices`. Navigation is handled by auto_route, so GetX is never
/// told when a page leaves the stack and the controller would stay alive for
/// the whole session. Wrapping the page with this scope deletes the controller
/// (calling `onClose`) when the route is disposed; it is recreated the next
/// time the page opens.
///
/// Usage on a page: implement `AutoRouteWrapper` and return
/// `AppControllerScopeLayout<FeatureController>(child: this)`.
/// Pages with route arguments hand them to the controller through [onInit],
/// which runs once, before the first build of the page.
class AppControllerScopeLayout<T extends GetxController> extends StatefulWidget {
  final Widget child;
  final void Function(T controller)? onInit;

  const AppControllerScopeLayout({super.key, required this.child, this.onInit});

  @override
  State<AppControllerScopeLayout<T>> createState() => _AppControllerScopeLayoutState<T>();
}

class _AppControllerScopeLayoutState<T extends GetxController> extends State<AppControllerScopeLayout<T>> {
  @override
  void initState() {
    super.initState();
    widget.onInit?.call(Get.find<T>());
  }

  @override
  void dispose() {
    if (Get.isRegistered<T>()) {
      Get.delete<T>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
