import 'package:xiangqi_flutter/domain/entities/move.dart';

enum AiDifficulty {
  easy(depth: 2, maxTimeMs: 200, label: 'Dễ (Mới tập)'),
  medium(depth: 3, maxTimeMs: 600, label: 'Trung bình (Vui vẻ)'),
  hard(depth: 5, maxTimeMs: 1200, label: 'Khó (Trêu các cụ)'),
  master(depth: 8, maxTimeMs: 2500, label: 'Siêu khó (Đại sư)');

  final int depth;
  final int maxTimeMs;
  final String label;
  const AiDifficulty({
    required this.depth,
    required this.maxTimeMs,
    required this.label,
  });
}

abstract class XiangqiEngine {
  Future<Move?> getBestMove(
    String fen,
    AiDifficulty difficulty, {
    List<String> fenHistory = const [],
  });
}
