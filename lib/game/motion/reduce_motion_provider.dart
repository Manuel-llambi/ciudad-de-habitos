import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the system asks to reduce motion. Starts off; whoever reads the
/// system setting publishes it with [set].
class ReduceMotion extends Notifier<bool> {
  @override
  bool build() => false;

  /// Replaces the value. Setting the same value again does not notify.
  void set(bool value) => state = value;
}

final reduceMotionProvider = NotifierProvider<ReduceMotion, bool>(
  ReduceMotion.new,
);
