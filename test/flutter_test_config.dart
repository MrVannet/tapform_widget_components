import 'dart:async';

import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

/// Enables leak tracking for every widget test in this package.
///
/// Objects that are never disposed (for example a [ChangeNotifier] created by
/// a widget and not released) fail the test. "Not garbage collected" checks
/// and objects created by test helpers are ignored, because they depend on GC
/// timing and on code outside this package.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  LeakTesting.enable();
  LeakTesting.settings = LeakTesting.settings
      .withTrackedAll()
      .withIgnored(allNotGCed: true, createdByTestHelpers: true);
  await testMain();
}
