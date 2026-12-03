import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundHelper {
  static bool isEnabled = true;

  static final AudioPlayer _player = AudioPlayer();
  static final Uint8List _moveSoundBytes = _generateWoodTapWav(
    frequency: 320,
    durationMs: 45,
  );
  static final Uint8List _captureSoundBytes = _generateWoodTapWav(
    frequency: 520,
    durationMs: 75,
  );

  /// Tiếng đặt quân cờ bình thường
  static Future<void> playMove() async {
    if (!isEnabled) return;
    await HapticFeedback.lightImpact();
    await _player.stop();
    await _player.play(BytesSource(_moveSoundBytes));
  }

  /// Tiếng ăn quân hoặc chiếu tướng
  static Future<void> playCaptureOrCheck() async {
    if (!isEnabled) return;
    await HapticFeedback.mediumImpact();
    await _player.stop();
    await _player.play(BytesSource(_captureSoundBytes));
  }

  /// Tự tổng hợp file âm thanh WAV tiếng gõ quân cờ trong bộ nhớ
  static Uint8List _generateWoodTapWav({
    required double frequency,
    required int durationMs,
  }) {
    const int sampleRate = 22050;
    final int numSamples = (sampleRate * durationMs) ~/ 1000;
    final int dataSize = numSamples * 2;
    final buffer = ByteData(44 + dataSize);

    // WAV Header
    buffer.setUint32(0, 0x52494646, Endian.big); // "RIFF"
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    buffer.setUint32(8, 0x57415645, Endian.big); // "WAVE"
    buffer.setUint32(12, 0x666d7420, Endian.big); // "fmt "
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    buffer.setUint32(36, 0x64617461, Endian.big); // "data"
    buffer.setUint32(40, dataSize, Endian.little);

    // Tạo sóng âm gõ gỗ tắt dần nhanh (decay)
    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double envelope = exp(-t * 65);
      final double wave =
          sin(2 * pi * frequency * t) +
          0.5 * sin(2 * pi * (frequency * 2.4) * t);
      final int sample = (wave * envelope * 20000).clamp(-32768, 32767).toInt();
      buffer.setInt16(44 + i * 2, sample, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
