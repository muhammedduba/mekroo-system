// Probe build of the app for the browser parity checks of phase 009 (not part of the app or the test suite):
//   flutter build web --release -t test/manual/parity_main.dart -o build/parity
// It runs the real app and exposes `window.__textBoxes()` (every text span with its line boxes) and
// `window.__decoBoxes()` (every box with a background or a border), in page coordinates, read from the render
// tree (exact, unlike the semantics DOM).
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_api_repository.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_repository.dart';
import 'package:mekroo_admin/main.dart' as app;

/// `--dart-define=PARITY_API=true`: the real data source (`GET` / `PUT /api/network`) instead of the demo one,
/// for the browser behaviour checks against a stub server.
const bool _useApi = bool.fromEnvironment('PARITY_API');

Future<void> main() async {
  // Registered before the app bindings, which then keep it (like the test harness)
  if (_useApi) Get.put<NetworkRepository>(NetworkApiRepository(), permanent: true);
  await app.main();
  globalContext['__textBoxes'] = (() => jsonEncode(_textBoxes()).toJS).toJS;
  globalContext['__decoBoxes'] = (() => jsonEncode(_decoBoxes()).toJS).toJS;
  globalContext['__centerOf'] = ((JSString label) => jsonEncode(_centerOf(label.toDart)).toJS).toJS;
  globalContext['__centersOf'] = ((JSString label) => jsonEncode(_centersOf(label.toDart)).toJS).toJS;
}

/// The page center of the first control named [label]: a tooltip (icon buttons) or a text, for a real click.
List<double>? _centerOf(String label) {
  final all = _centersOf(label);
  return all.isEmpty ? null : all.first;
}

/// The page centers of every control named [label], in tree order.
List<List<double>> _centersOf(String label) {
  final found = <List<double>>[];

  void visit(Element element) {
    final widget = element.widget;
    final isMatch =
        (widget is Tooltip && widget.message == label) ||
        (widget is RichText && widget.text.toPlainText().trim() == label);
    final render = element.renderObject;
    if (isMatch && render is RenderBox && render.attached && render.hasSize) {
      final center = render.localToGlobal(render.size.center(Offset.zero));
      found.add([center.dx, center.dy]);
      return;
    }
    element.visitChildElements(visit);
  }

  final root = WidgetsBinding.instance.rootElement;
  if (root != null) visit(root);
  return found;
}

/// Every painted box with a background color or a border (decorations and plain color fills): color,
/// border color and page rect.
List<Map<String, Object>> _decoBoxes() {
  final boxes = <Map<String, Object>>[];
  String hex(Color color) => '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}';

  void add(RenderBox render, Color? color, BorderSide side) {
    final borderColor = side.width > 0 && side.color.a > 0 ? hex(side.color) : null;
    final hasColor = color != null && color.a > 0;
    if (!hasColor && borderColor == null) return;
    final topLeft = render.localToGlobal(Offset.zero);
    boxes.add({
      'bg': hasColor ? hex(color) : '',
      'border': borderColor ?? '',
      'rect': [topLeft.dx, topLeft.dy, render.size.width, render.size.height],
    });
  }

  void visit(Element element) {
    final render = element.renderObject;
    if (element is RenderObjectElement && render is RenderBox && render.attached && render.hasSize) {
      final widget = element.widget;
      if (widget is ColoredBox) add(render, widget.color, BorderSide.none);
      if (render is RenderDecoratedBox && render.decoration is BoxDecoration) {
        final decoration = render.decoration as BoxDecoration;
        final border = decoration.border;
        add(
          render,
          decoration.color,
          border is Border ? (border.top.width > 0 ? border.top : border.bottom) : BorderSide.none,
        );
      }
    }
    element.visitChildElements(visit);
  }

  final root = WidgetsBinding.instance.rootElement;
  if (root != null) visit(root);
  return boxes;
}

List<Map<String, Object>> _textBoxes() {
  final boxes = <Map<String, Object>>[];

  void visit(RenderObject render) {
    if (render is RenderParagraph && render.attached && render.hasSize) {
      var offset = 0;
      render.text.visitChildren((span) {
        if (span is TextSpan && span.text != null && span.text!.isNotEmpty) {
          final text = span.text!;
          // One box per line: the runs of a line (mixed directions) are merged
          final byLine = <double, Rect>{};
          // Like the browser's text boxes, without the spaces at the ends
          final start = offset + (text.length - text.trimLeft().length);
          final end = offset + text.trimRight().length;
          for (final box in render.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end))) {
            final rect = box.toRect();
            byLine.update(rect.top, (line) => line.expandToInclude(rect), ifAbsent: () => rect);
          }
          final lines = byLine.values.map((line) {
            final topLeft = render.localToGlobal(line.topLeft);
            return [topLeft.dx, topLeft.dy, line.width, line.height];
          }).toList();
          if (lines.isNotEmpty && text.trim().isNotEmpty) boxes.add({'text': text, 'lines': lines});
        }
        offset += span is TextSpan ? (span.text?.length ?? 0) : 1;
        return true;
      });
    }
    render.visitChildren(visit);
  }

  final root = WidgetsBinding.instance.rootElement?.renderObject;
  if (root != null) visit(root);
  return boxes;
}
