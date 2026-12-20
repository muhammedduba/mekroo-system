import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_through_stack.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/utils/app_document_order_traversal_policy.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_controller.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import 'views/shell_banners_view.dart';
import 'views/shell_footer_view.dart';
import 'views/shell_header_view.dart';
import 'views/shell_page_heading_view.dart';
import 'views/shell_sidebar_view.dart';

/// The `Home()` frame: fixed sidebar on the right, and the scrolling main area with the header,
/// the page heading, the banners, the current screen and the footer.
@RoutePage()
class ShellPage extends GetView<ShellController> implements AutoRouteWrapper {
  const ShellPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<ShellController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    final sidebarWidth = ShellSidebarView.widthOf(context.screen);

    return AutoTabsRouter.builder(
      routes: AppPages.shellTabs,
      navigatorObservers: () => [controller.tabsObserver],
      builder: (context, children, tabsRouter) {
        return Scaffold(
          backgroundColor: AppColors.background,
          // Keyboard order of the original document: `aside` first, then `main`
          body: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Main area (`main`), next to the sidebar
                FocusTraversalOrder(
                  order: const NumericFocusOrder(2),
                  // Inside each part, Tab follows the document order (the original's DOM order)
                  child: FocusTraversalGroup(
                    policy: AppDocumentOrderTraversalPolicy(),
                    child: AnimatedPadding(
                      duration: context.motion(AppConstants.sidebarDuration),
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.only(right: sidebarWidth),
                      child: SingleChildScrollView(
                        controller: controller.scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const ShellHeaderView(),
                            _Content(
                              // The screens already shown stay alive: going back costs no rebuild
                              screen: AppFadeThroughStack(index: tabsRouter.activeIndex, children: children),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Sidebar, fixed on the right and above the main area
                Positioned(
                  top: AppDimensions.position0,
                  right: AppDimensions.position0,
                  bottom: AppDimensions.position0,
                  child: FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: FocusTraversalGroup(
                      policy: AppDocumentOrderTraversalPolicy(),
                      child: const ShellSidebarView(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// `.content`: at most 1900px wide and centered, padded per breakpoint.
class _Content extends StatelessWidget {
  final Widget screen;

  const _Content({required this.screen});

  EdgeInsets _padding(BuildContext context) {
    if (context.isMobile) {
      return const EdgeInsets.fromLTRB(
        AppDimensions.paddingOrMargin12,
        AppDimensions.paddingOrMargin22,
        AppDimensions.paddingOrMargin12,
        AppDimensions.paddingOrMargin0,
      );
    }
    if (context.isLaptopDown) {
      return const EdgeInsets.fromLTRB(
        AppDimensions.paddingOrMargin18,
        AppDimensions.paddingOrMargin24,
        AppDimensions.paddingOrMargin18,
        AppDimensions.paddingOrMargin0,
      );
    }
    return const EdgeInsets.fromLTRB(
      AppDimensions.paddingOrMargin30,
      AppDimensions.paddingOrMargin30,
      AppDimensions.paddingOrMargin30,
      AppDimensions.paddingOrMargin0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppDimensions.width1900),
        child: Padding(
          padding: _padding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [const ShellPageHeadingView(), const ShellBannersView(), screen, const ShellFooterView()],
          ),
        ),
      ),
    );
  }
}
