import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// Shows [builder] over the `.overlay` backdrop (`#15291f88` with a 4px blur), fading and scaling in
/// (deviation: the original appears at once).
///
/// [barrierDismissible]: a click on the backdrop closes it (the phone preview), or not (the modals).
/// Esc always closes it, focus stays inside while it is open and returns to the opener after.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = false,
}) async {
  // The opener gets the focus back when the overlay closes; if a confirmed action removed it, the focus
  // goes to the control nearest to where it was (FR-010 of 009)
  final opener = FocusManager.instance.primaryFocus;
  final openerScope = opener?.nearestScope;
  final openerRect = opener?.context != null ? opener!.rect : null;

  final result = await showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: AppStrings.confirmCancel.tr,
    barrierColor: AppColors.overlayScrim,
    transitionDuration: context.fade(AppConstants.dialogDuration),
    pageBuilder: (dialogContext, animation, secondaryAnimation) => CallbackShortcuts(
      // Esc closes even when the backdrop does not (the route only listens to it when dismissible)
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(dialogContext).maybePop()},
      child: _AppDialogFocusScope(child: Builder(builder: builder)),
    ),
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

      return BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppDimensions.blur4 * curved.value,
          sigmaY: AppDimensions.blur4 * curved.value,
        ),
        child: FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: dialogContext.reduceMotion
                ? kAlwaysCompleteAnimation
                // The box springs a little past its size as it lands (iOS sheet feel)
                : Tween(begin: AppConstants.dialogStartScale, end: AppConstants.scaleFull).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic),
                  ),
            child: child,
          ),
        ),
      );
    },
  );

  if (opener != null && openerScope != null && openerRect != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _refocusNearOpener(opener, openerScope, openerRect));
  }
  return result;
}

/// After the frame that applied the action: when the opener is gone, focuses the control nearest to it.
void _refocusNearOpener(FocusNode opener, FocusScopeNode scope, Rect openerRect) {
  final isOpenerUsable = opener.context != null && opener.canRequestFocus && !opener.skipTraversal;
  if (isOpenerUsable || scope.context == null) return;

  final candidates = scope.traversalDescendants.where((node) => node != opener && node.context != null);
  FocusNode? nearest;
  var nearestDistance = double.infinity;
  for (final node in candidates) {
    final distance = (node.rect.center - openerRect.center).distanceSquared;
    if (distance < nearestDistance) {
      nearest = node;
      nearestDistance = distance;
    }
  }
  nearest?.requestFocus();
}

/// The overlay's own focus scope: it takes the focus when it opens and Tab / Shift+Tab wrap inside it
/// (deviation D2 of 009: in the original, Tab leaves a modal for the page behind it).
class _AppDialogFocusScope extends StatefulWidget {
  final Widget child;

  const _AppDialogFocusScope({required this.child});

  @override
  State<_AppDialogFocusScope> createState() => _AppDialogFocusScopeState();
}

class _AppDialogFocusScopeState extends State<_AppDialogFocusScope> {
  final FocusScopeNode _node = FocusScopeNode(
    debugLabel: 'AppDialog',
    traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
  );

  @override
  void initState() {
    super.initState();
    _node.addListener(_moveIn);
  }

  /// An overlay without its own first focus (the phone preview) moves the focus to its first control.
  void _moveIn() {
    if (!_node.hasFocus) return;
    _node.removeListener(_moveIn);
    if (_node.hasPrimaryFocus) scheduleMicrotask(() => mounted ? _node.nextFocus() : null);
  }

  @override
  void dispose() {
    _node.removeListener(_moveIn);
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusScope(node: _node, autofocus: true, child: widget.child);
}
