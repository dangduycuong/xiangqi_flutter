import 'package:xiangqi_flutter/core/localization/app_language.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

class MoveNotationEntry {
  final int moveNumber;
  final Side side;
  final String notation;

  const MoveNotationEntry({
    required this.moveNumber,
    required this.side,
    required this.notation,
  });
}

class XiangqiNotationHelper {
  /// Tính điểm đánh giá thế trận (dương = Đỏ ưu thế, âm = Đen ưu thế)
  static double evaluateBoard(List<Piece?> board, Side currentTurn) {
    double score = 0.0;
    for (int idx = 0; idx < 90; idx++) {
      final piece = board[idx];
      if (piece == null) continue;

      final row = idx ~/ 9;
      final col = idx % 9;
      double val = _basePieceValue(piece.type);

      if (piece.type == PieceType.soldier) {
        final crossedRiver = piece.side == Side.red ? row <= 4 : row >= 5;
        if (crossedRiver) val += 1.2;
        if (col >= 3 && col <= 5) val += 0.3;
      } else if (piece.type == PieceType.cannon && col == 4) {
        val += 0.4;
      } else if (piece.type == PieceType.chariot && (col == 3 || col == 5)) {
        val += 0.3;
      }

      score += piece.side == Side.red ? val : -val;
    }

    score += currentTurn == Side.red ? 0.25 : -0.25;
    return score;
  }

  static double _basePieceValue(PieceType type) {
    switch (type) {
      case PieceType.general:
        return 100.0;
      case PieceType.chariot:
        return 9.0;
      case PieceType.cannon:
        return 4.5;
      case PieceType.horse:
        return 4.0;
      case PieceType.advisor:
        return 2.0;
      case PieceType.elephant:
        return 2.0;
      case PieceType.soldier:
        return 1.0;
    }
  }

  /// Chuyển đổi toàn bộ fenHistory thành danh sách kỳ phổ theo ngôn ngữ
  static List<MoveNotationEntry> buildHistory(
    List<String> fenHistory, {
    AppLanguage language = AppLanguage.vi,
  }) {
    final entries = <MoveNotationEntry>[];
    if (fenHistory.length < 2) return entries;

    for (int i = 0; i < fenHistory.length - 1; i++) {
      final b1 = FenHelper.fenToBoard(fenHistory[i]);
      final b2 = FenHelper.fenToBoard(fenHistory[i + 1]);
      int? fromIdx;
      int? toIdx;

      for (int sq = 0; sq < 90; sq++) {
        if (b1[sq] != null && b2[sq] == null) {
          fromIdx = sq;
        } else if (b1[sq] != b2[sq] && b2[sq] != null) {
          toIdx = sq;
        }
      }

      if (fromIdx != null && toIdx != null && b1[fromIdx] != null) {
        final piece = b1[fromIdx]!;
        final text = _formatNotation(piece, fromIdx, toIdx, language);
        entries.add(
          MoveNotationEntry(
            moveNumber: (i ~/ 2) + 1,
            side: piece.side,
            notation: text,
          ),
        );
      }
    }
    return entries;
  }

  static String _formatNotation(
    Piece piece,
    int from,
    int to,
    AppLanguage language,
  ) {
    final r1 = from ~/ 9;
    final c1 = from % 9;
    final r2 = to ~/ 9;
    final c2 = to % 9;

    final startFile = piece.side == Side.red ? (9 - c1) : (c1 + 1);
    final endFile = piece.side == Side.red ? (9 - c2) : (c2 + 1);
    final isDiagonalPiece =
        piece.type == PieceType.horse ||
        piece.type == PieceType.elephant ||
        piece.type == PieceType.advisor;
    final stepOrFile = isDiagonalPiece ? endFile : (r1 - r2).abs();

    if (language == AppLanguage.vi) {
      final name = _viPieceName(piece.type);
      if (r1 == r2) return '$name $startFile bình $endFile';
      final isForward = piece.side == Side.red ? (r2 < r1) : (r2 > r1);
      final dir = isForward ? 'tấn' : 'thoái';
      return '$name $startFile $dir $stepOrFile';
    }

    // Ký hiệu chuẩn quốc tế WXF (Ví dụ: C2=5, H8+7, R1-2)
    final code = _wxfPieceCode(piece.type);
    if (r1 == r2) return '$code$startFile=$endFile';
    final isForward = piece.side == Side.red ? (r2 < r1) : (r2 > r1);
    final sign = isForward ? '+' : '-';
    return '$code$startFile$sign$stepOrFile';
  }

  static String _viPieceName(PieceType type) {
    switch (type) {
      case PieceType.general:
        return 'Tướng';
      case PieceType.advisor:
        return 'Sĩ';
      case PieceType.elephant:
        return 'Tượng';
      case PieceType.horse:
        return 'Mã';
      case PieceType.chariot:
        return 'Xe';
      case PieceType.cannon:
        return 'Pháo';
      case PieceType.soldier:
        return 'Tốt';
    }
  }

  static String _wxfPieceCode(PieceType type) {
    switch (type) {
      case PieceType.general:
        return 'K';
      case PieceType.advisor:
        return 'A';
      case PieceType.elephant:
        return 'E';
      case PieceType.horse:
        return 'H';
      case PieceType.chariot:
        return 'R';
      case PieceType.cannon:
        return 'C';
      case PieceType.soldier:
        return 'P';
    }
  }
}
