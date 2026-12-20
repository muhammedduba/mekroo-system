import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports the laid out size of [child] every time it changes.
///
/// The callback runs after the frame, so it may safely call `setState`.
class AppMeasureSizeLayout extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const AppMeasureSizeLayout({super.key, required this.onChange, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderMeasureSize).onChange = onChange;
  }
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onChange);

  ValueChanged<Size> onChange;
  Size? _reportedSize;

  @override
  void performLayout() {
    super.performLayout();

    if (size == _reportedSize) return;
    _reportedSize = size;

    final reported = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(reported));
  }
}
