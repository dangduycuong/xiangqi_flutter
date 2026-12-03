import 'package:xiangqi_flutter/domain/entities/move.dart';

enum AiDifficulty {
  beginner(skillLevel: 1, depth: 3, maxTimeMs: 200, label: 'Cấp 1: Tập chơi'),
  easy(skillLevel: 5, depth: 6, maxTimeMs: 400, label: 'Cấp 2: Dễ (Vui vẻ)'),
  medium(skillLevel: 10, depth: 10, maxTimeMs: 800, label: 'Cấp 3: Trung bình'),
  hard(skillLevel: 15, depth: 14, maxTimeMs: 1200, label: 'Cấp 4: Cao thủ'),
  master(
    skillLevel: 20,
    depth: 20,
    maxTimeMs: 2000,
    label: 'Cấp 5: Kỳ vương (Tối đa)',
  );

  final int skillLevel; // Từ 0 (yếu nhất) đến 20 (mạnh nhất) của Pikafish
  final int depth;
  final int maxTimeMs;
  final String label;

  const AiDifficulty({
    required this.skillLevel,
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
