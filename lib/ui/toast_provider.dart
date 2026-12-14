import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A short notice shown at the bottom of the screen.
class ToastMessage {
  const ToastMessage({required this.title, required this.description});

  final String title;
  final String description;
}

/// The notice on screen, or `null`; one at a time, hidden after [visibleFor].
class ToastNotifier extends Notifier<ToastMessage?> {
  static const visibleFor = Duration(seconds: 4);

  Timer? _timer;

  @override
  ToastMessage? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// Shows [message], replacing the current one and restarting the timer.
  void show(ToastMessage message) {
    _timer?.cancel();
    state = message;
    _timer = Timer(visibleFor, () => state = null);
  }
}

final toastProvider =
    NotifierProvider<ToastNotifier, ToastMessage?>(ToastNotifier.new);
