import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

class SavedGameSettings {
  final AppLanguage? language;
  final bool? isSoundEnabled;
  final AiDifficulty? difficulty;

  const SavedGameSettings({
    this.language,
    this.isSoundEnabled,
    this.difficulty,
  });
}

class GameSettingsStorage {
  static const String _keyLanguage = 'app_language_code';
  static const String _keySound = 'app_sound_enabled';
  static const String _keyDifficulty = 'app_difficulty_skill';

  static Future<SavedGameSettings> load() async {
    final prefs = await SharedPreferences.getInstance();

    AppLanguage? language;
    final savedCode = prefs.getString(_keyLanguage);
    if (savedCode != null) {
      final matched = AppLanguage.values.where((e) => e.code == savedCode);
      if (matched.isNotEmpty) language = matched.first;
    }

    final isSoundEnabled = prefs.getBool(_keySound);

    AiDifficulty? difficulty;
    final savedSkill = prefs.getInt(_keyDifficulty);
    if (savedSkill != null) {
      final matchedDiff = AiDifficulty.values.where(
        (d) => d.skillLevel == savedSkill,
      );
      if (matchedDiff.isNotEmpty) difficulty = matchedDiff.first;
    }

    return SavedGameSettings(
      language: language,
      isSoundEnabled: isSoundEnabled,
      difficulty: difficulty,
    );
  }

  static Future<void> saveLanguage(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, language.code);
  }

  static Future<void> saveSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, enabled);
  }

  static Future<void> saveDifficulty(AiDifficulty difficulty) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyDifficulty, difficulty.skillLevel);
  }
}
