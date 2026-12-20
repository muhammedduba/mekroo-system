import 'package:get/get.dart';

class AppController extends GetxController {
  final isInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    isInitialized.value = true;
  }
}
