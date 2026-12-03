import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class SoundHelper {
  static bool isEnabled = true;

  static final AudioPlayer _player = AudioPlayer();
  static String? _moveFilePath;
  static String? _captureFilePath;
  static bool _isInitialized = false;

  /// Khởi tạo cấu hình âm thanh iOS và tạo sẵn 2 file WAV trong thư mục tạm
  static Future<void> _initIfNeeded() async {
    if (_isInitialized) return;

    // Ép iOS phát âm thanh ngay cả khi bật chế độ Im lặng (Silent Mode)
    await AudioPlayer.global.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );

    final tempDir = await getTemporaryDirectory();

    final moveFile = File('${tempDir.path}/xiangqi_move.wav');
    await moveFile.writeAsBytes(
      _generateWoodTapWav(frequency: 320, durationMs: 45),
      flush: true,
    );
    _moveFilePath = moveFile.path;

    final captureFile = File('${tempDir.path}/xiangqi_capture.wav');
    await captureFile.writeAsBytes(
      _generateWoodTapWav(frequency: 520, durationMs: 75),
      flush: true,
    );
    _captureFilePath = captureFile.path;

    await _player.setReleaseMode(ReleaseMode.stop);
    _isInitialized = true;
  }

  /// Tiếng đặt quân cờ bình thường
  static Future<void> playMove() async {
    if (!isEnabled) return;
    await _initIfNeeded();
    await HapticFeedback.lightImpact();
    if (_moveFilePath != null) {
      await _player.stop();
      await _player.play(DeviceFileSource(_moveFilePath!));
    }
  }

  /// Tiếng ăn quân hoặc chiếu tướng
  static Future<void> playCaptureOrCheck() async {
    if (!isEnabled) return;
    await _initIfNeeded();
    await HapticFeedback.mediumImpact();
    if (_captureFilePath != null) {
      await _player.stop();
      await _player.play(DeviceFileSource(_captureFilePath!));
    }
  }

  /// Tự tổng hợp file âm thanh WAV tiếng gõ quân cờ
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
