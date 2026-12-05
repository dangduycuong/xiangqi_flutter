import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';

typedef JsonMap = Map<String, dynamic>;

class CustomPuzzleStorage {
  static const String _storageKey = 'user_custom_xiangqi_puzzles_v1';

  static Future<PuzzleList> loadPuzzles() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_storageKey);
    if (rawJson == null || rawJson.isEmpty) return [];

    final decoded = jsonDecode(rawJson) as List;
    return decoded.map((item) {
      final map = item as JsonMap;
      final titleStr = map['title'] as String? ?? 'Thế cờ tự tạo';
      return XiangqiPuzzle(
        id: map['id'] as String,
        difficulty: PuzzleDifficulty.hard,
        fen: map['fen'] as String,
        isCustom: true,
        titles: {
          AppLanguage.vi: titleStr,
          AppLanguage.en: titleStr,
          AppLanguage.zhHans: titleStr,
          AppLanguage.zhHant: titleStr,
        },
        hints: {
          AppLanguage.vi: 'Thế cờ do người chơi tự thiết lập',
          AppLanguage.en: 'Custom puzzle created by user',
          AppLanguage.zhHans: '玩家自定义残局',
          AppLanguage.zhHant: '玩家自定義殘局',
        },
      );
    }).toList();
  }

  static Future<void> savePuzzle({
    required String title,
    required String fen,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadPuzzles();

    final newEntry = {
      'id': 'custom_${DateTime.now().millisecondsSinceEpoch}',
      'title': title.trim().isEmpty
          ? 'Thế cờ #${existing.length + 1}'
          : title.trim(),
      'fen': fen,
    };

    final serialized = existing
        .map(
          (p) => {'id': p.id, 'title': p.title(AppLanguage.vi), 'fen': p.fen},
        )
        .toList();
    serialized.insert(0, newEntry);

    await prefs.setString(_storageKey, jsonEncode(serialized));
  }

  static Future<void> deletePuzzle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadPuzzles();
    final remaining = existing
        .where((p) => p.id != id)
        .map(
          (p) => {'id': p.id, 'title': p.title(AppLanguage.vi), 'fen': p.fen},
        )
        .toList();
    await prefs.setString(_storageKey, jsonEncode(remaining));
  }
}
