import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/welcome/design/controller/welcome_controller.dart';
import 'views/welcome_city_form_view.dart';
import 'views/welcome_header_view.dart';

@RoutePage()
class WelcomePage extends GetView<WelcomeController>
    implements AutoRouteWrapper {
  const WelcomePage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<WelcomeController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingOrMargin24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header: Brand Title, 3D Van, Welcome Text
              WelcomeHeaderView(),

              SizedBox(height: AppDimensions.paddingOrMargin24),

              // City Form: City dropdown, Continue button, Contact support
              WelcomeCityFormView(),
            ],
          ),
        ),
      ),
    );
  }
}
