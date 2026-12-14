import 'package:flutter/services.dart';

/// generates haptics from an android audio session.
class Audiohabtics {
  static const _channel = MethodChannel('audiohabtics');

  /// checks whether the device supports audio haptics.
  static Future<bool> isSupported() async {
    return await _channel.invokeMethod<bool>('isSupported') ?? false;
  }

  /// attaches haptics to a player that allows haptic channels.
  static Future<bool> enable(int sessionId) async {
    RangeError.checkValueInInterval(sessionId, 1, 0x7fffffff, 'sessionId');
    return await _channel.invokeMethod<bool>('enable', sessionId) ?? false;
  }

  /// releases the active effect.
  static Future<void> disable() => _channel.invokeMethod<void>('disable');
}
