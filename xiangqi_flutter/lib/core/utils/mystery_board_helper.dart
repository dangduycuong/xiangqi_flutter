import 'dart:math';

import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';

class MysteryBoardHelper {
  /// Tạo bàn cờ úp chuẩn với 15 quân mỗi bên được úp và xáo trộn ngẫu nhiên
  static List<Piece?> createShuffledMysteryBoard({Random? random}) {
    final rng = random ?? Random();
    final standardBoard = FenHelper.fenToBoard(
      BoardConstants.initialFenRedFirst,
    );

    final redPool = <PieceType>[];
    final blackPool = <PieceType>[];

    for (final p in standardBoard) {
      if (p != null && p.type != PieceType.general) {
        if (p.side == Side.red) {
          redPool.add(p.type);
        } else {
          blackPool.add(p.type);
        }
      }
    }

    redPool.shuffle(rng);
    blackPool.shuffle(rng);

    int redIdx = 0;
    int blackIdx = 0;
    final mysteryBoard = List<Piece?>.filled(BoardConstants.totalSquares, null);

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final basePiece = standardBoard[i];
      if (basePiece == null) continue;

      if (basePiece.type == PieceType.general) {
        mysteryBoard[i] = basePiece;
      } else if (basePiece.side == Side.red) {
        mysteryBoard[i] = Piece(
          side: Side.red,
          type: redPool[redIdx++],
          isFaceDown: true,
          disguiseType: basePiece.type,
        );
      } else {
        mysteryBoard[i] = Piece(
          side: Side.black,
          type: blackPool[blackIdx++],
          isFaceDown: true,
          disguiseType: basePiece.type,
        );
      }
    }

    return mysteryBoard;
  }

  static double _pieceValue(Piece p) {
    if (p.isFaceDown) return 32.0;
    return switch (p.type) {
      PieceType.general => 10000.0,
      PieceType.chariot => 90.0,
      PieceType.cannon => 48.0,
      PieceType.horse => 42.0,
      PieceType.advisor => 26.0,
      PieceType.elephant => 26.0,
      PieceType.soldier => 16.0,
    };
  }

  static double _evaluateBoard(List<Piece?> board, Side rootSide) {
    double score = 0.0;
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null) continue;
      final row = i ~/ BoardConstants.cols;
      double val = _pieceValue(p);

      // Thưởng nhẹ cho quân đã lật và tiến sang phần sân đối phương
      if (!p.isFaceDown) {
        val += 3.0;
        if (p.type == PieceType.soldier) {
          final crossed = p.side == Side.red ? row <= 4 : row >= 5;
          if (crossed) val += 10.0;
        }
      }

      if (p.side == rootSide) {
        score += val;
      } else {
        score -= val;
      }
    }
    return score;
  }

  static List<Move> _generateOrderedMoves(List<Piece?> board, Side side) {
    final captures = <Move>[];
    final quiets = <Move>[];

    for (int from = 0; from < BoardConstants.totalSquares; from++) {
      final piece = board[from];
      if (piece == null || piece.side != side) continue;

      final targets = MoveValidator.getValidMoves(board, from);
      for (final to in targets) {
        final move = Move(from: from, to: to);
        if (board[to] != null) {
          captures.add(move);
        } else {
          quiets.add(move);
        }
      }
    }

    // Ưu tiên xét các nước ăn quân trước để cắt tỉa Alpha-Beta nhanh và chính xác
    captures.sort((a, b) {
      final valA = _pieceValue(board[a.to]!);
      final valB = _pieceValue(board[b.to]!);
      return valB.compareTo(valA);
    });

    return [...captures, ...quiets];
  }

  static List<Piece?> _simulateMove(List<Piece?> board, Move move) {
    final nextBoard = List<Piece?>.from(board);
    final moving = nextBoard[move.from]!;
    // Khi mô phỏng lật quân, dùng giá trị trung bình của quân úp thay vì nhìn trộm quân thật
    nextBoard[move.to] = moving.isFaceDown
        ? moving.copyWith(isFaceDown: false, type: PieceType.horse)
        : moving;
    nextBoard[move.from] = null;
    return nextBoard;
  }

  static double _alphaBeta(
    List<Piece?> board,
    int depth,
    double alpha,
    double beta,
    Side currentSide,
    Side rootSide,
  ) {
    final moves = _generateOrderedMoves(board, currentSide);
    if (moves.isEmpty) {
      return currentSide == rootSide ? -9000.0 - depth : 9000.0 + depth;
    }
    if (depth <= 0) {
      return _evaluateBoard(board, rootSide);
    }

    final nextSide = currentSide == Side.red ? Side.black : Side.red;
    final isMaximizing = currentSide == rootSide;

    if (isMaximizing) {
      double best = -999999.0;
      for (final move in moves) {
        final nextBoard = _simulateMove(board, move);
        final val = _alphaBeta(
          nextBoard,
          depth - 1,
          alpha,
          beta,
          nextSide,
          rootSide,
        );
        if (val > best) best = val;
        if (best > alpha) alpha = best;
        if (beta <= alpha) break;
      }
      return best;
    } else {
      double best = 999999.0;
      for (final move in moves) {
        final nextBoard = _simulateMove(board, move);
        final val = _alphaBeta(
          nextBoard,
          depth - 1,
          alpha,
          beta,
          nextSide,
          rootSide,
        );
        if (val < best) best = val;
        if (best < beta) beta = best;
        if (beta <= alpha) break;
      }
      return best;
    }
  }

  /// Chọn nước đi thông minh (nhìn trước 2 nước phản đòn) cho cả AI và Gợi ý trong Cờ Úp
  static Move? pickSmartMysteryMove(List<Piece?> board, Side side) {
    final moves = _generateOrderedMoves(board, side);
    if (moves.isEmpty) return null;

    final rng = Random();
    final enemySide = side == Side.red ? Side.black : Side.red;
    Move? bestMove;
    double bestScore = -999999.0;

    for (final move in moves) {
      final movingPiece = board[move.from]!;
      final nextBoard = _simulateMove(board, move);

      // Tìm kiếm 2 lớp (1 nước mình đi + 1 nước phản đòn mạnh nhất của đối phương)
      double score = _alphaBeta(
        nextBoard,
        2,
        -999999.0,
        999999.0,
        enemySide,
        side,
      );

      // Khuyến khích nhẹ việc mở nắp quân úp nếu nước đi đó an toàn
      if (movingPiece.isFaceDown) {
        score += 4.0;
      }

      // Tạo độ tự nhiên nhẹ giữa các nước ngang điểm nhau
      score += rng.nextDouble() * 0.5;

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  /// Danh sách tất cả các loại quân có thể chọn khi người chơi muốn đổi quân đã lật
  static const List<PieceType> customizableTypes = [
    PieceType.chariot,
    PieceType.cannon,
    PieceType.horse,
    PieceType.elephant,
    PieceType.advisor,
    PieceType.soldier,
  ];
}
