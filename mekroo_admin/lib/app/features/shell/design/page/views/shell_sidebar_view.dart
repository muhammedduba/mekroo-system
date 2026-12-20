import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_animated_size_fade.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/enums/app_screen_enum.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_avatar_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_flex_shrink_row_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_link_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_gradients.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_controller.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_event.dart';

import 'shell_nav_glider_view.dart';
import 'shell_nav_item_view.dart';

/// `aside.sidebar`: 224px, 185px at ≤1200, 74px icons only at ≤1000, hidden at ≤650.
///
/// The width animates between breakpoints; the content is laid out at its final width and clipped
/// meanwhile, so nothing reflows mid-animation.
class ShellSidebarView extends GetView<ShellController> {
  const ShellSidebarView({super.key});

  static double widthOf(AppScreenEnum screen) => switch (screen) {
    AppScreenEnum.mobile => AppDimensions.width0,
    AppScreenEnum.tablet => AppDimensions.width74,
    AppScreenEnum.laptop => AppDimensions.width185,
    AppScreenEnum.desktop || AppScreenEnum.wide => AppDimensions.width224,
  };

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final isHidden = screen == AppScreenEnum.mobile;

    // Hidden on phones: it slides out as icons only, like the ≤1000 rules it also inherits
    final contentWidth = isHidden ? AppDimensions.width74 : widthOf(screen);
    // `box-sizing:border-box`: the content starts after the 1px left border
    final border = isHidden ? AppDimensions.border0 : AppDimensions.border1;

    return ExcludeFocus(
      excluding: isHidden,
      child: ExcludeSemantics(
        excluding: isHidden,
        child: AnimatedContainer(
          duration: context.motion(AppConstants.sidebarDuration),
          curve: Curves.easeOutCubic,
          width: widthOf(screen),
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(color: AppColors.white),
          foregroundDecoration: isHidden
              ? null
              : const BoxDecoration(
                  border: Border(
                    left: BorderSide(color: AppColors.sidebarBorder, width: AppDimensions.border1),
                  ),
                ),
          child: Padding(
            padding: EdgeInsets.only(left: border),
            child: OverflowBox(
              alignment: Alignment.topRight,
              minWidth: contentWidth - border,
              maxWidth: contentWidth - border,
              child: const _SidebarContent(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Brand, workspace card, nav label, navigation, side tip (pushed to the bottom) and profile.
/// Scrolls on its own when the window is too short (deviation D3).
class _SidebarContent extends GetView<ShellController> {
  const _SidebarContent();

  EdgeInsets _padding(BuildContext context) {
    if (context.isTabletDown) {
      return const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingOrMargin24,
        horizontal: AppDimensions.paddingOrMargin10,
      );
    }
    if (context.isLaptopDown) {
      return const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingOrMargin25,
        horizontal: AppDimensions.paddingOrMargin12,
      );
    }
    return const EdgeInsets.symmetric(
      vertical: AppDimensions.paddingOrMargin30,
      horizontal: AppDimensions.paddingOrMargin18,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFull = !context.isTabletDown;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Padding(
              padding: _padding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Brand(),
                  _Collapsible(visible: isFull, child: const _WorkspaceCard()),
                  _Collapsible(visible: isFull, child: const _NavLabel()),

                  // Navigation
                  Obx(() {
                    final tab = controller.workspace.value.tab;

                    // `nav` (a flex item: the first button's top margin stays inside it)
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppDimensions.paddingOrMargin4),
                        // The active background flows from item to item
                        ShellNavGliderView(
                          activeIndex: WorkspaceTabEnum.navItems.indexOf(tab.navTab),
                          items: [
                            for (final item in WorkspaceTabEnum.navItems)
                              ShellNavItemView(
                                icon: _navIcon(item),
                                // The sidebar names are the breadcrumb names of the four screens
                                label: item.breadcrumbKey.tr,
                                isActive: tab.navTab == item,
                                isCurrent: tab == item,
                                onPressed: () => controller.on(event: ShellEvent.navItemPressed(item)),
                              ),
                          ],
                        ),
                      ],
                    );
                  }),

                  // `.side-tip { margin-top:auto }`
                  const Spacer(),
                  _Collapsible(visible: isFull, child: const _SideTip()),
                  _Collapsible(visible: isFull, child: const _Profile()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static IconData _navIcon(WorkspaceTabEnum item) => switch (item) {
    WorkspaceTabEnum.dashboard => LucideIcons.layoutDashboard,
    WorkspaceTabEnum.routes || WorkspaceTabEnum.edit => LucideIcons.route,
    WorkspaceTabEnum.cities => LucideIcons.building2,
    WorkspaceTabEnum.settings => LucideIcons.settings,
  };
}

/// Parts hidden at ≤1000 (`display:none`), collapsing with the sidebar width.
class _Collapsible extends StatelessWidget {
  final bool visible;
  final Widget child;

  const _Collapsible({required this.visible, required this.child});

  /// While collapsing in the narrow sidebar, the part keeps the ≤1200 content width (185 − 2 × 12) and is clipped.
  static const double _collapsingWidth = AppDimensions.width185 - 2 * AppDimensions.paddingOrMargin12;

  @override
  Widget build(BuildContext context) {
    return AppAnimatedSizeFade(
      visible: visible,
      duration: AppConstants.sidebarDuration,
      child: visible
          ? child
          : OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              alignment: AlignmentDirectional.topStart,
              minWidth: _collapsingWidth,
              maxWidth: _collapsingWidth,
              child: child,
            ),
    );
  }
}

/// `.brand`: the rotated gradient bus icon, "مكــروو" and "لوحة التحكم". A link to the top of the page (`href="#"`).
class _Brand extends GetView<ShellController> {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final isFull = !context.isTabletDown;
    final title = AppStrings.brandName.tr;
    final caption = AppStrings.brandCaption.tr;

    return Padding(
      padding: isFull
          ? const EdgeInsets.fromLTRB(
              AppDimensions.paddingOrMargin14,
              AppDimensions.paddingOrMargin0,
              AppDimensions.paddingOrMargin14,
              AppDimensions.paddingOrMargin28,
            )
          : const EdgeInsets.fromLTRB(
              AppDimensions.paddingOrMargin5,
              AppDimensions.paddingOrMargin0,
              AppDimensions.paddingOrMargin5,
              AppDimensions.paddingOrMargin25,
            ),
      // Hover: 85% opacity (deviation D1 of 009)
      child: AppLinkLayout(
        onPressed: () => controller.on(
          event: ShellEvent.brandPressed(duration: context.motion(AppConstants.screenTransitionDuration)),
        ),
        semanticsLabel: '$title $caption',
        radius: AppDimensions.radius14,
        builder: (context, isHovered) => AnimatedOpacity(
          opacity: isHovered ? AppConstants.opacityLinkHover : AppConstants.opacity01,
          duration: context.fade(AppConstants.hoverDuration),
          child: ExcludeSemantics(
            // `display:flex`: at 1001–1200 the row overflows and the icon gives up the width (down to its 27px svg;
            // `flex-shrink:0` at ≤1000)
            child: AppFlexShrinkRowLayout(
              children: [
                AppFlexShrinkItem(
                  basis: AppDimensions.width42,
                  minWidth: isFull ? AppDimensions.iconSize27 : AppDimensions.width42,
                  child: Transform.rotate(
                    angle: AppDimensions.brandIconRotation * math.pi / 180,
                    child: Container(
                      height: AppDimensions.height48,
                      decoration: BoxDecoration(
                        gradient: AppGradients.brandIcon,
                        borderRadius: BorderRadius.circular(AppDimensions.radius14),
                      ),
                      child: const Icon(LucideIcons.busFront, size: AppDimensions.iconSize27, color: AppColors.white),
                    ),
                  ),
                ),

                // `.brand b`, hidden at ≤1000
                AppAnimatedSizeFade(
                  visible: isFull,
                  axis: Axis.horizontal,
                  duration: AppConstants.sidebarDuration,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: AppDimensions.gap13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          softWrap: false,
                          style: AppTextStyle.bold(
                            context.isLaptopDown ? AppDimensions.fontSize25 : AppDimensions.fontSize30,
                          ).copyWith(letterSpacing: AppDimensions.letterSpacingTight),
                        ),
                        const SizedBox(height: AppDimensions.paddingOrMargin5),
                        Text(
                          caption,
                          maxLines: 1,
                          softWrap: false,
                          style: AppTextStyle.regular(AppDimensions.fontSize10)
                              .copyWith(color: AppColors.brandCaption, letterSpacing: AppDimensions.letterSpacingNone),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `.workspace`: "م", "إدارة شبكة النقل" / "مساحة العمل الرئيسية" and a chevron (not interactive).
class _WorkspaceCard extends StatelessWidget {
  const _WorkspaceCard();

  @override
  Widget build(BuildContext context) {
    final fontSize = context.isLaptopDown ? AppDimensions.fontSize09 : AppDimensions.fontSize11;
    final textStyle = AppTextStyle.regular(fontSize);

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingOrMargin12,
        horizontal: AppDimensions.paddingOrMargin8,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.workspaceBorder, width: AppDimensions.border1),
        borderRadius: BorderRadius.circular(AppDimensions.radius10),
      ),
      // `display:flex`: when the texts do not fit (1001–1200), the icon and the texts both give up width
      child: AppFlexShrinkRowLayout(
        gap: AppDimensions.gap9,
        children: [
          // `.workspace-icon` (30px wide, down to its letter)
          AppFlexShrinkItem(
            basis: AppDimensions.width30,
            child: Container(
              height: AppDimensions.height32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.workspaceIconBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radius7),
              ),
              child: Text(AppStrings.avatarInitial.tr, style: textStyle.copyWith(color: AppColors.workspaceIcon)),
            ),
          ),
          _TitleWithCaption(
            title: AppStrings.workspaceName.tr,
            caption: AppStrings.workspaceCaption.tr,
            style: textStyle,
          ),
          const Icon(LucideIcons.chevronLeft, size: AppDimensions.iconSize16, color: AppColors.text),
        ],
      ),
    );
  }
}

/// `.nav-label` (a `<p>`: line height 1.9).
class _NavLabel extends StatelessWidget {
  const _NavLabel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingOrMargin14,
        AppDimensions.paddingOrMargin32,
        AppDimensions.paddingOrMargin14,
        AppDimensions.paddingOrMargin13,
      ),
      child: Text(
        AppStrings.navLabel.tr,
        style: AppTextStyle.paragraph(AppDimensions.fontSize10).copyWith(color: AppColors.navLabel),
      ),
    );
  }
}

/// `.side-tip`: Layers icon, "شبكة أوضح، رحلة أسهل", its text and the app design link (new tab).
class _SideTip extends GetView<ShellController> {
  const _SideTip();

  @override
  Widget build(BuildContext context) {
    final link = AppStrings.sideTipLink.tr;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingOrMargin21,
        horizontal: AppDimensions.paddingOrMargin14,
      ),
      decoration: BoxDecoration(
        gradient: AppGradients.sideTip,
        border: Border.all(color: AppColors.sideTipBorder, width: AppDimensions.border1),
        borderRadius: BorderRadius.circular(AppDimensions.radius13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // An inline `<svg>` on the text baseline: its line also holds the 13px strut's descent below it
          const Padding(
            padding: EdgeInsets.only(bottom: AppDimensions.strutDescent13),
            child: Icon(LucideIcons.layers, size: AppDimensions.iconSize22, color: AppColors.sideTipIcon),
          ),

          // `.side-tip b { display:block; margin:12px 0 }`
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin12),
            child: Text(AppStrings.sideTipTitle.tr, style: AppTextStyle.bold(AppDimensions.fontSize11)),
          ),

          // `<p>`: default bottom margin of 1em
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin10),
            child: Text(AppStrings.sideTipText.tr, style: AppTextStyle.paragraph(AppDimensions.fontSize10)),
          ),

          // `.side-tip a` (target="_blank"); `.side-tip svg` also colors its arrow. Hover underlines the text
          // (deviation D1 of 009)
          AppLinkLayout(
            onPressed: () => controller.on(event: ShellEvent.appDesignPressed()),
            semanticsLabel: link,
            url: Uri.parse(AppUrls.appDesign),
            builder: (context, isHovered) => ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppDimensions.gap10,
                children: [
                  Flexible(
                    child: Text(
                      link,
                      style: AppTextStyle.regular(AppDimensions.fontSize10).copyWith(
                        color: AppColors.sideTipLink,
                        decoration: isHovered ? TextDecoration.underline : TextDecoration.none,
                        decorationColor: AppColors.sideTipLink,
                      ),
                    ),
                  ),
                  const Icon(LucideIcons.arrowUpRight, size: AppDimensions.iconSize15, color: AppColors.sideTipIcon),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `.profile`: avatar, "مدير الشبكة" / "مساحة خاصة وآمنة" and the live dot at the far end.
class _Profile extends StatelessWidget {
  const _Profile();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingOrMargin3,
        AppDimensions.paddingOrMargin23,
        AppDimensions.paddingOrMargin3,
        AppDimensions.paddingOrMargin0,
      ),
      child: Row(
        spacing: AppDimensions.gap10,
        children: [
          // `.profile {font-size:11px}`
          const AppAvatarLayout(fontSize: AppDimensions.fontSize11),

          // `margin-right:auto` on the live dot: the texts keep their width and the dot goes to the far end
          Expanded(
            child: _TitleWithCaption(
              title: AppStrings.profileName.tr,
              caption: AppStrings.profileCaption.tr,
              style: AppTextStyle.regular(AppDimensions.fontSize11),
            ),
          ),
          const AppLiveDotLayout(),
        ],
      ),
    );
  }
}

/// A line of text with the `.workspace small` / `.profile small` caption under it.
class _TitleWithCaption extends StatelessWidget {
  final String title;
  final String caption;
  final TextStyle style;

  const _TitleWithCaption({required this.title, required this.caption, required this.style});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: style),
        const SizedBox(height: AppDimensions.paddingOrMargin5),
        Text(caption, style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.sidebarCaption)),
      ],
    );
  }
}
