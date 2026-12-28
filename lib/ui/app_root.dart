import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Restarts the app as on the first launch, with no habit. Overridden by
/// [AppRoot]; reading it anywhere else is a bug.
final appRestartProvider = Provider<VoidCallback>(
  (ref) => throw UnimplementedError('overridden in AppRoot'),
);
