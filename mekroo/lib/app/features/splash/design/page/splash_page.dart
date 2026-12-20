import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';
import 'views/splash_brand_view.dart';
import 'views/splash_scene_view.dart';

@RoutePage()
class SplashPage extends GetView<SplashController> implements AutoRouteWrapper {
  const SplashPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<SplashController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Floor, van and its shadow
          SplashSceneView(),

          // App name and loading
          SplashBrandView(),
        ],
      ),
    );
  }
}
