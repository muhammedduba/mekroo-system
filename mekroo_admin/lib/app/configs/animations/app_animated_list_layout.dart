import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';

import 'app_fade_slide_in.dart';
import 'app_size_fade.dart';

/// A column of keyed [children] that animates its changes (Constitution IV):
/// - the children of the first build stagger in;
/// - a new key grows and fades in, a removed key shrinks and fades out;
/// - when the keys change order, each child slides from where it was drawn to its new place.
///
/// Children keep their state (focus, text, open disclosures) when they move. Size changes alone
/// slide nothing. With reduced motion every change is instant.
class AppAnimatedListLayout extends StatefulWidget {
  /// In visual order, top first. Every child needs a unique key.
  final List<Widget> children;

  const AppAnimatedListLayout({super.key, required this.children});

  @override
  State<AppAnimatedListLayout> createState() => _AppAnimatedListLayoutState();
}

/// One child shown by the list, kept while it leaves.
class _Entry {
  final Key key;
  final AnimationController presence;
  final bool isInitial;
  Widget child;
  bool isLeaving = false;

  _Entry({required this.key, required this.child, required this.presence, required this.isInitial});
}

class _AppAnimatedListLayoutState extends State<AppAnimatedListLayout> with TickerProviderStateMixin {
  late final AnimationController _move = AnimationController(vsync: this, value: 1);
  late final Animation<double> _moveCurve = CurvedAnimation(parent: _move, curve: Curves.easeOutCubic);
  final List<_Entry> _entries = [];

  /// Incremented when the keys change order: the children slide on their next paint.
  int _moveVersion = 0;

  @override
  void initState() {
    super.initState();
    for (final child in widget.children) {
      _entries.add(_newEntry(child, isInitial: true, presence: 1));
    }
  }

  @override
  void didUpdateWidget(covariant AppAnimatedListLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final duration = context.motion(AppConstants.listPresenceDuration);
    final byKey = {for (final entry in _entries) entry.key: entry};
    final newKeys = {for (final child in widget.children) child.key!};

    final oldOrder = [
      for (final entry in _entries)
        if (!entry.isLeaving && newKeys.contains(entry.key)) entry.key,
    ];

    // Leaving: keep the entry after its previous neighbour until it has shrunk away
    final leaving = <Key?, List<_Entry>>{};
    Key? previous;
    for (final entry in _entries) {
      if (!newKeys.contains(entry.key)) {
        if (!entry.isLeaving && duration != Duration.zero) {
          entry
            ..isLeaving = true
            ..presence.duration = duration
            ..presence.reverse();
        }
        if (entry.isLeaving) leaving.putIfAbsent(previous, () => []).add(entry);
      } else {
        previous = entry.key;
      }
    }

    final next = <_Entry>[...?leaving[null]];
    for (final child in widget.children) {
      final key = child.key!;
      final entry = byKey[key];
      if (entry == null) {
        final added = _newEntry(child, isInitial: false, presence: duration == Duration.zero ? 1 : 0);
        added.presence
          ..duration = duration
          ..forward();
        next.add(added);
      } else {
        entry.child = child;
        if (entry.isLeaving) {
          // Back before it was gone
          entry
            ..isLeaving = false
            ..presence.duration = duration
            ..presence.forward();
        }
        next.add(entry);
      }
      next.addAll(leaving[key] ?? const []);
    }

    for (final entry in _entries) {
      if (!next.contains(entry)) _disposeAfterFrame(entry.presence);
    }
    _entries
      ..clear()
      ..addAll(next);

    final newOrder = [
      for (final entry in _entries)
        if (!entry.isLeaving && byKey.containsKey(entry.key)) entry.key,
    ];
    if (!_sameOrder(oldOrder, newOrder)) {
      _moveVersion++;
      _move
        ..duration = context.motion(AppConstants.listMoveDuration)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.presence.dispose();
    }
    _move.dispose();
    super.dispose();
  }

  _Entry _newEntry(Widget child, {required bool isInitial, required double presence}) {
    late final _Entry entry;
    final controller = AnimationController(vsync: this, value: presence)
      ..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && entry.isLeaving && mounted) {
          setState(() => _entries.remove(entry));
          _disposeAfterFrame(entry.presence);
        }
      });
    entry = _Entry(key: child.key!, child: child, presence: controller, isInitial: isInitial);
    return entry;
  }

  /// Its builder still listens until the next frame removes it.
  static void _disposeAfterFrame(AnimationController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  static bool _sameOrder(List<Key> a, List<Key> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    var initialIndex = 0;

    return _MoveAnchor(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in _entries)
            KeyedSubtree(
              key: entry.key,
              child: _Move(
                animation: _moveCurve,
                version: _moveVersion,
                child: _presence(entry, entry.isInitial ? initialIndex++ : 0),
              ),
            ),
        ],
      ),
    );
  }

  Widget _presence(_Entry entry, int index) {
    Widget child = AnimatedBuilder(
      animation: entry.presence,
      builder: (context, child) =>
          AppSizeFade(factor: Curves.easeOutCubic.transform(entry.presence.value), child: child!),
      // Full width, like a block in the column (the size-fade loosens its child)
      child: SizedBox(width: double.infinity, child: entry.child),
    );
    if (entry.isInitial) child = AppFadeSlideIn(index: index, child: child);

    // A leaving child can no longer be used
    return IgnorePointer(
      ignoring: entry.isLeaving,
      child: ExcludeFocus(
        excluding: entry.isLeaving,
        child: ExcludeSemantics(excluding: entry.isLeaving, child: child),
      ),
    );
  }
}

/// Marks the list box the children measure their positions against.
class _MoveAnchor extends SingleChildRenderObjectWidget {
  const _MoveAnchor({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMoveAnchor();
}

class _RenderMoveAnchor extends RenderProxyBox {}

/// Slides its child from where it was last drawn when the list [version] changes (FLIP).
class _Move extends SingleChildRenderObjectWidget {
  final Animation<double> animation;
  final int version;

  const _Move({required this.animation, required this.version, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMove(animation, version);

  @override
  void updateRenderObject(BuildContext context, _RenderMove renderObject) {
    renderObject
      ..animation = animation
      ..version = version;
  }
}

class _RenderMove extends RenderProxyBox {
  _RenderMove(this._animation, this._version) : _paintedVersion = _version;

  Animation<double> _animation;
  int _version;

  /// The version of the last paint; a newer one starts a slide.
  int _paintedVersion;

  /// Where the child was drawn last time, in the list box.
  Offset? _lastDrawn;

  /// Start of the current slide, relative to the layout position.
  Offset _from = Offset.zero;

  /// The offset the child is drawn at, relative to its layout position.
  Offset _translation = Offset.zero;

  set animation(Animation<double> value) {
    if (value == _animation) return;
    if (attached) _animation.removeListener(markNeedsPaint);
    _animation = value;
    if (attached) _animation.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  set version(int value) {
    if (value == _version) return;
    _version = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _animation.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _animation.removeListener(markNeedsPaint);
    super.detach();
  }

  RenderObject? get _anchor {
    var node = parent;
    while (node != null && node is! _RenderMoveAnchor) {
      node = node.parent;
    }
    return node;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final anchor = _anchor;
    if (anchor == null) {
      super.paint(context, offset);
      return;
    }

    final position = MatrixUtils.transformPoint(getTransformTo(anchor), Offset.zero);
    if (_version != _paintedVersion) {
      _paintedVersion = _version;
      _from = _lastDrawn == null ? Offset.zero : _lastDrawn! - position;
    }
    _translation = _animation.isCompleted ? Offset.zero : _from * (1 - _animation.value);
    _lastDrawn = position + _translation;
    super.paint(context, offset + _translation);
  }

  /// Hit where the child is drawn, not where it is laid out.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position - _translation)) return false;
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return result.addWithPaintOffset(
      offset: _translation,
      position: position,
      hitTest: (result, transformed) => super.hitTestChildren(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(_translation.dx, _translation.dy, 0, 1);
  }
}
