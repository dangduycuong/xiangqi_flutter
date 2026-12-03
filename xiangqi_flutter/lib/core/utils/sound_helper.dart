import 'package:flutter/services.dart';

class SoundHelper {
  /// Tiếng đặt quân cờ bình thường
  static Future<void> playMove() async {
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.lightImpact();
  }

  /// Tiếng ăn quân hoặc chiếu tướng (rung mạnh hơn)
  static Future<void> playCaptureOrCheck() async {
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.mediumImpact();
  }
}
