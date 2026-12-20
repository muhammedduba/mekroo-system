import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// The golden baselines are drawn on Windows, the project's reference platform (research R7). Text is
/// rasterized differently elsewhere, so other systems run the tests without comparing pixels.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (!Platform.isWindows) goldenFileComparator = _NoComparisonComparator();
  await testMain();
}

class _NoComparisonComparator extends GoldenFileComparator {
  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async => true;

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {}
}
