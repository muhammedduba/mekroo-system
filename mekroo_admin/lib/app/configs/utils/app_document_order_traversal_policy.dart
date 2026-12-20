import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/widgets.dart';

/// The browser's Tab order: focusable controls in document order, which here is the order of their
/// widgets in the tree (the widget tree mirrors the original's DOM).
///
/// [WidgetOrderTraversalPolicy] follows the order in which focus nodes were attached instead, so a
/// control built later (the map tools, a field shown after a load) would come late.
class AppDocumentOrderTraversalPolicy extends FocusTraversalPolicy with DirectionalFocusTraversalPolicyMixin {
  AppDocumentOrderTraversalPolicy({super.requestFocusCallback});

  @override
  Iterable<FocusNode> sortDescendants(Iterable<FocusNode> descendants, FocusNode currentNode) {
    final nodes = descendants.toList();
    final byElement = <Element, FocusNode>{
      for (final node in nodes)
        if (node.context case final Element element) element: node,
    };
    if (byElement.length < nodes.length) return nodes;

    final position = <FocusNode, int>{};
    var index = 0;
    void visit(Element element) {
      final node = byElement[element];
      if (node != null) position[node] = index++;
      if (position.length < byElement.length) element.visitChildElements(visit);
    }

    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return nodes;
    visit(root);

    mergeSort(nodes, compare: (a, b) => (position[a] ?? index).compareTo(position[b] ?? index));
    return nodes;
  }
}
