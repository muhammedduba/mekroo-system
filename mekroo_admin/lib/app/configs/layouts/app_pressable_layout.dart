import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';

import 'app_focus_ring_layout.dart';

enum AppPressEffect { scale, none }

/// Web interaction base of every clickable element (`button`, `nav button`, `.route-card`…).
///
/// Pointer cursor (not-allowed when disabled), hover callback, keyboard focus ring and
/// activation with Enter / Space, and a short press scale (skipped with reduced motion).
/// [onTap] null disables it.
class AppPressableLayout extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final AppPressEffect effect;
  final double scale;
  final ValueChanged<bool>? onHover;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticsLabel;
  final double radius;

  /// Expanded state of a disclosure button (`<summary>`), null for other buttons.
  final bool? expanded;

  /// An `<a>`: announced as a link (to [linkUrl] when it has one) instead of a button.
  final bool isLink;
  final Uri? linkUrl;

  const AppPressableLayout({
    super.key,
    required this.child,
    required this.onTap,
    this.effect = AppPressEffect.scale,
    this.scale = AppConstants.pressScale,
    this.onHover,
    this.focusNode,
    this.autofocus = false,
    this.semanticsLabel,
    this.radius = AppDimensions.radius8,
    this.expanded,
    this.isLink = false,
    this.linkUrl,
  });

  @override
  State<AppPressableLayout> createState() => _AppPressableLayoutState();
}

class _AppPressableLayoutState extends State<AppPressableLayout> {
  bool _isPressed = false;
  bool _isFocusVisible = false;
  bool _isHovered = false;

  /// Whether the focus came with a key held down (Tab, or Enter that opened an overlay). Chrome's
  /// `:focus-visible` shows no ring on a button focused by code after a click; Flutter would, because it counts a
  /// mouse as a keyboard for focus highlights.
  bool _isKeyboardFocus = false;

  bool get _isEnabled => widget.onTap != null;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  void _setHovered(bool value) {
    _isHovered = value;
    if (_isEnabled) widget.onHover?.call(value);
  }

  @override
  void didUpdateWidget(covariant AppPressableLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A control that becomes disabled under the pointer drops its hover and press states.
    if (!_isEnabled && oldWidget.onTap != null) {
      _isPressed = false;
      if (_isHovered) {
        // The parent is building right now: tell it after the frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_isEnabled) widget.onHover?.call(false);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isScale = widget.effect == AppPressEffect.scale;

    Widget content = widget.child;

    if (isScale) {
      content = AnimatedScale(
        // No press scale with reduced motion (contracts §3 of 009)
        scale: _isPressed && !context.reduceMotion ? widget.scale : AppConstants.scaleFull,
        // Sinks fast under the pointer, springs back a little past its size on release (iOS feel)
        duration: context.motion(_isPressed ? AppConstants.pressDuration : AppConstants.pressReleaseDuration),
        curve: _isPressed ? Curves.easeOut : Curves.easeOutBack,
        child: content,
      );
    }

    // Its own node (like a `<button>`), so it never merges with the texts around it; with a label, the
    // visible text inside is not read a second time
    return Semantics(
      container: true,
      button: !widget.isLink,
      link: widget.isLink,
      linkUrl: widget.linkUrl,
      enabled: _isEnabled,
      expanded: widget.expanded,
      label: widget.semanticsLabel,
      child: MouseRegion(
        cursor: _isEnabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: FocusableActionDetector(
          enabled: _isEnabled,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          mouseCursor: MouseCursor.defer,
          onShowFocusHighlight: (value) => setState(() => _isFocusVisible = value),
          onFocusChange: (focused) =>
              setState(() => _isKeyboardFocus = focused && HardwareKeyboard.instance.logicalKeysPressed.isNotEmpty),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
          child: AppFocusRingLayout(
            visible: _isFocusVisible && _isKeyboardFocus,
            radius: widget.radius,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: _isEnabled ? (_) => _setPressed(true) : null,
              onTapUp: _isEnabled
                  ? (_) {
                      _setPressed(false);
                      widget.onTap!();
                    }
                  : null,
              onTapCancel: () => _setPressed(false),
              child: widget.semanticsLabel != null ? ExcludeSemantics(child: content) : content,
            ),
          ),
        ),
      ),
    );
  }
}
