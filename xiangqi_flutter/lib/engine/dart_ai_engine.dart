import 'dart:isolate';
import 'dart:math';

import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

class DartAiEngine implements XiangqiEngine {
  @override
  Future<Move?> getBestMove(String fen, AiDifficulty difficulty) async {
    // Đẩy toàn bộ quá trình tính toán sang một Isolate (luồng riêng)
    return await Isolate.run(() => _findBestMoveSync(fen, difficulty.depth));
  }

  /// Hàm chạy độc lập bên trong Isolate
  static Move? _findBestMoveSync(String fen, int maxDepth) {
    final board = FenHelper.fenToBoard(fen);
    final aiSide = FenHelper.getTurnFromFen(fen);
    final allMoves = _generateAllValidMoves(board, aiSide);

    if (allMoves.isEmpty) return null;

    // Sắp xếp ưu tiên nước ăn quân lên trước để cắt tỉa Alpha-Beta nhanh hơn
    allMoves.sort((a, b) {
      final capA = board[a.to] != null ? 1 : 0;
      final capB = board[b.to] != null ? 1 : 0;
      return capB.compareTo(capA);
    });

    Move? bestMove;
    int bestScore = -999999;
    int alpha = -999999;
    const int beta = 999999;
    final random = Random();

    for (final move in allMoves) {
      final nextBoard = List<Piece?>.from(board);
      nextBoard[move.to] = nextBoard[move.from];
      nextBoard[move.from] = null;

      final nextSide = aiSide == Side.red ? Side.black : Side.red;
      final score = -_alphaBeta(
        nextBoard,
        maxDepth - 1,
        -beta,
        -alpha,
        nextSide,
      );

      // Cộng chút ngẫu nhiên nhỏ (0..4 điểm) để máy không đánh rập khuôn 100%
      final jitterScore = score + random.nextInt(5);

      if (jitterScore > bestScore) {
        bestScore = jitterScore;
        bestMove = move;
      }
      if (score > alpha) {
        alpha = score;
      }
    }

    return bestMove;
  }

  /// Thuật toán Negamax + Alpha-Beta Pruning
  static int _alphaBeta(
    List<Piece?> board,
    int depth,
    int alpha,
    int beta,
    Side currentSide,
  ) {
    if (depth == 0) {
      return _evaluateBoard(board, currentSide);
    }

    final moves = _generateAllValidMoves(board, currentSide);
    if (moves.isEmpty) {
      // Bị chiếu bí hoặc hết nước đi -> Trả về điểm thua cực lớn
      return -100000 - depth * 100;
    }

    // Ưu tiên xét nước ăn quân trước
    moves.sort((a, b) {
      final capA = board[a.to] != null ? 1 : 0;
      final capB = board[b.to] != null ? 1 : 0;
      return capB.compareTo(capA);
    });

    int bestScore = -999999;
    final nextSide = currentSide == Side.red ? Side.black : Side.red;

    for (final move in moves) {
      final nextBoard = List<Piece?>.from(board);
      nextBoard[move.to] = nextBoard[move.from];
      nextBoard[move.from] = null;

      final score = -_alphaBeta(nextBoard, depth - 1, -beta, -alpha, nextSide);

      if (score > bestScore) {
        bestScore = score;
      }
      if (score > alpha) {
        alpha = score;
      }
      if (alpha >= beta) {
        break; // Cắt tỉa nhánh thừa
      }
    }

    return bestScore;
  }

  /// Lấy toàn bộ nước đi hợp lệ của một phe
  static List<Move> _generateAllValidMoves(List<Piece?> board, Side side) {
    final moves = <Move>[];
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.side == side) {
        final targets = MoveValidator.getValidMoves(board, i);
        for (final to in targets) {
          moves.add(Move(from: i, to: to));
        }
      }
    }
    return moves;
  }

  /// Hàm chấm điểm thế trận cho phe [perspectiveSide]
  static int _evaluateBoard(List<Piece?> board, Side perspectiveSide) {
    int totalScore = 0;

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final piece = board[i];
      if (piece == null) continue;

      final pieceValue = _getPieceValue(piece, i);
      if (piece.side == perspectiveSide) {
        totalScore += pieceValue;
      } else {
        totalScore -= pieceValue;
      }
    }

    return totalScore;
  }

  /// Tính điểm cơ bản + điểm vị trí đứng của từng quân
  static int _getPieceValue(Piece piece, int index) {
    final row = index ~/ BoardConstants.cols;
    final col = index % BoardConstants.cols;
    // Quy đổi tọa độ về góc nhìn của quân Đỏ (hàng 9 là đáy)
    final r = piece.side == Side.red ? row : (9 - row);

    int base = switch (piece.type) {
      PieceType.general => 10000,
      PieceType.chariot => 900,
      PieceType.cannon => 450,
      PieceType.horse => 400,
      PieceType.elephant => 200,
      PieceType.advisor => 200,
      PieceType.soldier =>
        r <= 4 ? 200 : 100, // Tốt qua sông tăng gấp đôi giá trị
    };

    // Thưởng điểm vị trí chiến thuật
    int positionalBonus = 0;
    if (piece.type == PieceType.cannon && col == 4) {
      positionalBonus += 30; // Khuyến khích đóng Pháo đầu
    } else if (piece.type == PieceType.horse &&
        (col >= 2 && col <= 6) &&
        r <= 7) {
      positionalBonus += 25; // Khuyến khích nhảy Mã lên trung lộ
    } else if (piece.type == PieceType.chariot && (col == 3 || col == 5)) {
      positionalBonus += 20; // Khuyến khích xuất Xe chiếm lộ sườn
    } else if (piece.type == PieceType.soldier &&
        r <= 4 &&
        (col >= 3 && col <= 5)) {
      positionalBonus += 40; // Tốt qua sông áp sát cung
    }

    return base + positionalBonus;
  }
}
