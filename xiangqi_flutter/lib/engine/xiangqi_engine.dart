import 'package:xiangqi_flutter/domain/entities/move.dart';

enum AiDifficulty {
  easy(depth: 1, label: 'Dễ (Mới tập)'),
  medium(depth: 2, label: 'Trung bình (Vui vẻ)'),
  hard(depth: 3, label: 'Khó (Trêu các cụ)');

  final int depth;
  final String label;
  const AiDifficulty({required this.depth, required this.label});
}

abstract class XiangqiEngine {
  /// Nhận chuỗi FEN hiện tại và độ khó, trả về nước đi tốt nhất
  Future<Move?> getBestMove(String fen, AiDifficulty difficulty);
}
