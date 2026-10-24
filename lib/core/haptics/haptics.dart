import 'package:flutter/services.dart';

/// The haptics table from DESIGN.md §9, through Android's
/// `HapticFeedbackConstants` with Flutter fallbacks.
class Haptics {
  const Haptics([this._channel = const MethodChannel('tyler/haptics')]);

  final MethodChannel _channel;

  /// Recording starts or stops; a message is kept.
  Future<void> confirm() => _perform('confirm', HapticFeedback.mediumImpact);

  /// Delete (with Undo); an error.
  Future<void> reject() => _perform('reject', HapticFeedback.heavyImpact);

  /// The time-window slider steps.
  Future<void> clockTick() =>
      _perform('clockTick', HapticFeedback.selectionClick);

  /// Arrival opens, once.
  Future<void> longPress() => _perform('longPress', HapticFeedback.heavyImpact);

  Future<void> _perform(String name, Future<void> Function() fallback) async {
    try {
      final done = await _channel.invokeMethod<bool>('perform', name);
      if (done != true) await fallback();
    } on MissingPluginException {
      await fallback();
    } on PlatformException {
      await fallback();
    }
  }
}
