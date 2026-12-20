import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum AppPressEffect { scale, color, scaleAndColor, containerColor }

class AppPressableLayout extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final AppPressEffect effect;
  final double scale;
  final Color? foregroundColor;
  final Color? pressedForegroundColor;
  final Color? backgroundColor;
  final Color? pressedBackgroundColor;
  final Color? borderColor;
  final Color? pressedBorderColor;
  final double? radius;
  final double? borderWidth;
  final Duration duration;

  const AppPressableLayout({
    super.key,
    required this.child,
    required this.onTap,
    this.effect = AppPressEffect.scale,
    this.scale = 0.96,
    this.foregroundColor,
    this.pressedForegroundColor,
    this.backgroundColor,
    this.pressedBackgroundColor,
    this.borderColor,
    this.pressedBorderColor,
    this.radius,
    this.borderWidth,
    this.duration = const Duration(milliseconds: 120),
  });

  @override
  State<AppPressableLayout> createState() => _AppPressableLayoutState();
}

class _AppPressableLayoutState extends State<AppPressableLayout> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isScale = widget.effect == AppPressEffect.scale ||
        widget.effect == AppPressEffect.scaleAndColor;

    final isColor = widget.effect == AppPressEffect.color ||
        widget.effect == AppPressEffect.scaleAndColor;

    final isContainerColor = widget.effect == AppPressEffect.containerColor;

    Widget content = widget.child;

    final hasContainerProps = widget.backgroundColor != null ||
        widget.pressedBackgroundColor != null ||
        widget.borderColor != null ||
        widget.pressedBorderColor != null;

    if (isContainerColor || hasContainerProps) {
      content = AnimatedContainer(
        duration: widget.duration,
        decoration: BoxDecoration(
          color: _isPressed
              ? widget.pressedBackgroundColor ?? widget.pressedForegroundColor
              : widget.backgroundColor ?? Colors.transparent,
          borderRadius: BorderRadius.circular(widget.radius ?? 12),
          border: (widget.borderColor != null || widget.pressedBorderColor != null)
              ? Border.all(
                  color: _isPressed
                      ? widget.pressedBorderColor ?? widget.borderColor ?? Colors.transparent
                      : widget.borderColor ?? Colors.transparent,
                  width: widget.borderWidth ?? 1.0,
                )
              : null,
        ),
        child: widget.child,
      );
    }

    if (isColor || widget.foregroundColor != null) {
      final currentColor = _isPressed
          ? widget.pressedForegroundColor ?? widget.foregroundColor
          : widget.foregroundColor;

      if (currentColor != null) {
        content = IconTheme(
          data: IconThemeData(color: currentColor),
          child: DefaultTextStyle(
            style: DefaultTextStyle.of(context).style.copyWith(color: currentColor),
            child: content,
          ),
        );
      }
    }

    if (isScale) {
      // Sinks fast under the finger, springs back past its size on release (iOS feel).
      content = AnimatedScale(
        scale: _isPressed ? widget.scale : 1.0,
        duration: _isPressed ? widget.duration : widget.duration * 3,
        curve: _isPressed ? Curves.easeOut : Curves.easeOutBack,
        child: content,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        _setPressed(true);
      },
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap();
      },
      onTapCancel: () => _setPressed(false),
      child: content,
    );
  }
}
