import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';

import 'app_pressable_layout.dart';

/// An `<a>`: the shared web interaction of [AppPressableLayout] announced as a link, with its hover
/// state given to [builder] so each link draws its own hover look (deviation D1 of 009: the original
/// links have no hover rule).
class AppLinkLayout extends StatefulWidget {
  final VoidCallback onPressed;
  final String semanticsLabel;
  final Uri? url;
  final double radius;
  final AppPressEffect effect;
  final Widget Function(BuildContext context, bool isHovered) builder;

  const AppLinkLayout({
    super.key,
    required this.onPressed,
    required this.semanticsLabel,
    required this.builder,
    this.url,
    this.radius = AppDimensions.radius4,
    this.effect = AppPressEffect.scale,
  });

  @override
  State<AppLinkLayout> createState() => _AppLinkLayoutState();
}

class _AppLinkLayoutState extends State<AppLinkLayout> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return AppPressableLayout(
      onTap: widget.onPressed,
      isLink: true,
      linkUrl: widget.url,
      effect: widget.effect,
      radius: widget.radius,
      semanticsLabel: widget.semanticsLabel,
      onHover: (value) => setState(() => _isHovered = value),
      child: widget.builder(context, _isHovered),
    );
  }
}
