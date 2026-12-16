import 'dart:math';

import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/domain/rules/piece_movement_rules.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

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

  /// Suy luận danh sách các loại quân chưa lộ hết trên bàn để tính giá trị an toàn của quân úp
  static Map<Side, double> _calcDynamicHiddenValues(List<Piece?> board) {
    const initialCounts = {
      PieceType.chariot: 2,
      PieceType.cannon: 2,
      PieceType.horse: 2,
      PieceType.advisor: 2,
      PieceType.elephant: 2,
      PieceType.soldier: 5,
    };
    final result = <Side, double>{};

    for (final s in [Side.red, Side.black]) {
      final revealed = <PieceType, int>{};
      int faceDownOnBoard = 0;

      for (final p in board) {
        if (p == null || p.side != s || p.type == PieceType.general) continue;
        if (p.isFaceDown) {
          faceDownOnBoard++;
        } else if (p.disguiseType != PieceType.general) {
          revealed[p.type] = (revealed[p.type] ?? 0) + 1;
        }
      }

      if (faceDownOnBoard == 0) {
        result[s] = 35.0;
        continue;
      }

      // Tìm các loại quân chưa lộ đủ số lượng gốc và tính trung bình an toàn (thiên về cận dưới)
      final possibleValues = <double>[];
      for (final entry in initialCounts.entries) {
        final left = entry.value - (revealed[entry.key] ?? 0);
        for (int k = 0; k < left; k++) {
          possibleValues.add(_revealedTypeValue(entry.key));
        }
      }

      if (possibleValues.isEmpty) {
        result[s] = 35.0;
      } else {
        possibleValues.sort();
        // Lấy trung bình của nửa dưới (các quân yếu nhất còn sót lại) để không bao giờ đánh giá quá cao quân úp
        final takeCount = max(1, (possibleValues.length / 2).ceil());
        double sum = 0.0;
        for (int i = 0; i < takeCount; i++) {
          sum += possibleValues[i];
        }
        result[s] = (sum / takeCount).clamp(22.0, 62.0);
      }
    }

    return result;
  }

  static double _revealedTypeValue(PieceType type) {
    return switch (type) {
      PieceType.general => 10000.0,
      PieceType.chariot => 160.0,
      PieceType.cannon => 74.0,
      PieceType.horse => 68.0,
      PieceType.advisor => 36.0,
      PieceType.elephant => 34.0,
      PieceType.soldier => 20.0,
    };
  }

  static double _pieceValue(Piece p, Map<Side, double> hiddenValues) {
    if (p.isFaceDown) return hiddenValues[p.side] ?? 42.0;
    if (p.disguiseType == PieceType.general) {
      return (hiddenValues[p.side] ?? 42.0) + 12.0;
    }
    return _revealedTypeValue(p.type);
  }

  static bool _isAttackedBy(List<Piece?> board, int targetIdx, Side attacker) {
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null || p.side != attacker) continue;
      final movePiece = Piece(side: p.side, type: p.effectiveMovementType);
      final allowFull = !p.isFaceDown && p.type != PieceType.general;
      final moves = PieceMovementRules.getPseudoLegalMoves(
        board,
        i,
        movePiece,
        allowFullBoardAdvisorElephant: allowFull,
      );
      if (moves.contains(targetIdx)) return true;
    }
    return false;
  }

  static double _evaluateBoard(
    List<Piece?> board,
    Side rootSide,
    Map<Side, double> hiddenValues,
  ) {
    double score = 0.0;
    int enemyKingIdx = -1;
    int myKingIdx = -1;

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null) continue;
      final row = i ~/ BoardConstants.cols;
      final col = i % BoardConstants.cols;
      final relRow = p.side == Side.red ? (9 - row) : row;
      final oppSide = p.side == Side.red ? Side.black : Side.red;

      if (p.type == PieceType.general) {
        if (p.side == rootSide) {
          myKingIdx = i;
        } else {
          enemyKingIdx = i;
        }
      }

      double val = _pieceValue(p, hiddenValues);

      if (p.type == PieceType.general) {
        val -= relRow * 22.0 + (col - 4).abs() * 12.0;
      } else if (!p.isFaceDown) {
        val += 6.0 + relRow * 0.6;
        // Thưởng lớn khi quân tấn công áp sát cung Tướng đối phương
        if (relRow >= 7 && (col >= 2 && col <= 6)) {
          val += (p.type == PieceType.chariot) ? 28.0 : 16.0;
        }
        if (p.disguiseType != PieceType.general &&
            p.type == PieceType.soldier &&
            relRow >= 5) {
          val += 14.0;
        }
        if (_isAttackedBy(board, i, oppSide)) {
          final defended = _isAttackedBy(board, i, p.side);
          if (!defended) {
            val -= val * 1.25;
          } else if (p.disguiseType != PieceType.general &&
              p.type == PieceType.chariot) {
            val -= 125.0;
          } else if (p.disguiseType != PieceType.general &&
              (p.type == PieceType.cannon || p.type == PieceType.horse)) {
            val -= 52.0;
          }
        }
      }

      if (p.side == rootSide) {
        score += val;
      } else {
        score -= val;
      }
    }

    // Phạt nặng nếu Tướng của mình đang bị chiếu hoặc bị bịt hết đường thở
    if (myKingIdx != -1) {
      if (MoveValidator.isKingInCheck(board, rootSide)) {
        score -= 140.0;
      }
      final myKingMoves = MoveValidator.getValidMoves(board, myKingIdx);
      if (myKingMoves.isEmpty) {
        score -= 65.0;
      }
    }

    if (enemyKingIdx != -1) {
      final enemySide = rootSide == Side.red ? Side.black : Side.red;
      if (MoveValidator.isKingInCheck(board, enemySide)) {
        score += 45.0;
      }
      if (score > 80.0) {
        final kingMoves = MoveValidator.getValidMoves(board, enemyKingIdx);
        score += (4 - kingMoves.length) * 20.0;
      }
    }

    return score;
  }

  static List<Move> _generateOrderedMoves(
    List<Piece?> board,
    Side side,
    Map<Side, double> hiddenValues, {
    bool capturesOnly = false,
  }) {
    final captures = <Move>[];
    final kingMoves = <Move>[];
    final flips = <Move>[];
    final quiets = <Move>[];

    for (int from = 0; from < BoardConstants.totalSquares; from++) {
      final piece = board[from];
      if (piece == null || piece.side != side) continue;

      final targets = MoveValidator.getValidMoves(board, from);
      for (final to in targets) {
        if (capturesOnly && board[to] == null) continue;
        final move = Move(from: from, to: to);
        if (board[to] != null) {
          captures.add(move);
        } else if (piece.type == PieceType.general) {
          kingMoves.add(move);
        } else if (piece.isFaceDown) {
          flips.add(move);
        } else {
          quiets.add(move);
        }
      }
    }

    captures.sort((a, b) {
      final victimA = board[a.to]!;
      final victimB = board[b.to]!;
      final scoreA = (!victimA.isFaceDown && victimA.type == PieceType.chariot)
          ? 5000.0
          : _pieceValue(victimA, hiddenValues) * 10 -
                _pieceValue(board[a.from]!, hiddenValues);
      final scoreB = (!victimB.isFaceDown && victimB.type == PieceType.chariot)
          ? 5000.0
          : _pieceValue(victimB, hiddenValues) * 10 -
                _pieceValue(board[b.from]!, hiddenValues);
      return scoreB.compareTo(scoreA);
    });

    if (capturesOnly) return captures;
    return [...captures, ...kingMoves, ...flips, ...quiets];
  }

  static List<Piece?> _simulateMove(List<Piece?> board, Move move) {
    final nextBoard = List<Piece?>.from(board);
    final moving = nextBoard[move.from]!;
    nextBoard[move.to] = moving.isFaceDown
        ? moving.copyWith(
            isFaceDown: false,
            type: PieceType.horse,
            disguiseType: PieceType.general,
          )
        : moving;
    nextBoard[move.from] = null;
    return nextBoard;
  }

  static double _quiescence(
    List<Piece?> board,
    double alpha,
    double beta,
    Side currentSide,
    Side rootSide,
    Map<Side, double> hiddenValues,
    int qDepth,
    Stopwatch timer,
  ) {
    final standPat = _evaluateBoard(board, rootSide, hiddenValues);
    if (qDepth >= 4 || timer.elapsedMilliseconds > 2200) return standPat;

    final isMax = currentSide == rootSide;
    if (isMax) {
      if (standPat >= beta) return beta;
      if (standPat > alpha) alpha = standPat;
    } else {
      if (standPat <= alpha) return alpha;
      if (standPat < beta) beta = standPat;
    }

    final captures = _generateOrderedMoves(
      board,
      currentSide,
      hiddenValues,
      capturesOnly: true,
    );
    final nextSide = currentSide == Side.red ? Side.black : Side.red;

    if (isMax) {
      for (final move in captures) {
        final score = _quiescence(
          _simulateMove(board, move),
          alpha,
          beta,
          nextSide,
          rootSide,
          hiddenValues,
          qDepth + 1,
          timer,
        );
        if (score >= beta) return beta;
        if (score > alpha) alpha = score;
      }
      return alpha;
    } else {
      for (final move in captures) {
        final score = _quiescence(
          _simulateMove(board, move),
          alpha,
          beta,
          nextSide,
          rootSide,
          hiddenValues,
          qDepth + 1,
          timer,
        );
        if (score <= alpha) return alpha;
        if (score < beta) beta = score;
      }
      return beta;
    }
  }

  static double _alphaBeta(
    List<Piece?> board,
    int depth,
    double alpha,
    double beta,
    Side currentSide,
    Side rootSide,
    Map<Side, double> hiddenValues,
    Stopwatch timer,
  ) {
    final moves = _generateOrderedMoves(board, currentSide, hiddenValues);
    if (moves.isEmpty) {
      return currentSide == rootSide
          ? -9500.0 - depth * 10
          : 9500.0 + depth * 10;
    }
    if (depth <= 0 || timer.elapsedMilliseconds > 2200) {
      return _quiescence(
        board,
        alpha,
        beta,
        currentSide,
        rootSide,
        hiddenValues,
        0,
        timer,
      );
    }

    final nextSide = currentSide == Side.red ? Side.black : Side.red;
    final isMaximizing = currentSide == rootSide;

    if (isMaximizing) {
      double best = -999999.0;
      for (final move in moves) {
        final val = _alphaBeta(
          _simulateMove(board, move),
          depth - 1,
          alpha,
          beta,
          nextSide,
          rootSide,
          hiddenValues,
          timer,
        );
        if (val > best) best = val;
        if (best > alpha) alpha = best;
        if (beta <= alpha) break;
      }
      return best;
    } else {
      double best = 999999.0;
      for (final move in moves) {
        final val = _alphaBeta(
          _simulateMove(board, move),
          depth - 1,
          alpha,
          beta,
          nextSide,
          rootSide,
          hiddenValues,
          timer,
        );
        if (val < best) best = val;
        if (best < beta) beta = best;
        if (beta <= alpha) break;
      }
      return best;
    }
  }

  /// Chọn nước đi thông minh cho cả AI và Gợi ý trong Cờ Úp theo từng cấp độ
  static Move? pickSmartMysteryMove(
    List<Piece?> board,
    Side side, {
    AiDifficulty difficulty = AiDifficulty.medium,
    List<String> fenHistory = const [],
  }) {
    final timer = Stopwatch()..start();
    final hiddenValues = _calcDynamicHiddenValues(board);
    final moves = _generateOrderedMoves(board, side, hiddenValues);
    if (moves.isEmpty) return null;
    if (moves.length == 1) return moves.first;

    int pieceCount = 0;
    for (final p in board) {
      if (p != null) pieceCount++;
    }

    final int maxMillis = switch (difficulty) {
      AiDifficulty.beginner => 150,
      AiDifficulty.easy => 350,
      AiDifficulty.medium => 800,
      AiDifficulty.hard => 1200,
      AiDifficulty.master => 1800,
    };

    final int searchDepth = switch (difficulty) {
      AiDifficulty.beginner => 1,
      AiDifficulty.easy => 2,
      AiDifficulty.medium => pieceCount <= 12 ? 3 : 2,
      AiDifficulty.hard => pieceCount <= 16 ? 3 : 2,
      AiDifficulty.master => pieceCount <= 20 ? 3 : 2,
    };

    final historyKeys = fenHistory
        .map((fen) => fen.split(' ').take(2).join(' '))
        .toSet();
    final rng = Random();
    final enemySide = side == Side.red ? Side.black : Side.red;
    Move bestMove = moves.first;
    double bestScore = -999999.0;

    for (final move in moves) {
      if (timer.elapsedMilliseconds > maxMillis) break;

      final movingPiece = board[move.from]!;
      final targetPiece = board[move.to];
      final nextSimBoard = _simulateMove(board, move);
      double score = _alphaBeta(
        nextSimBoard,
        searchDepth,
        -999999.0,
        999999.0,
        enemySide,
        side,
        hiddenValues,
        timer,
      );

      if (MoveValidator.isKingInCheck(nextSimBoard, enemySide)) {
        score += 20.0;
      }

      if (targetPiece != null &&
          !targetPiece.isFaceDown &&
          targetPiece.type == PieceType.chariot) {
        score += 24.0;
      }

      if (movingPiece.isFaceDown) {
        final fromRow = move.from ~/ BoardConstants.cols;
        final isBackRank =
            (side == Side.red && fromRow == 9) ||
            (side == Side.black && fromRow == 0);
        score += isBackRank ? 22.0 : 14.0;
      }

      final realBoard = List<Piece?>.from(board);
      realBoard[move.to] = movingPiece.isFaceDown
          ? movingPiece.copyWith(isFaceDown: false)
          : movingPiece;
      realBoard[move.from] = null;
      final nextKey = FenHelper.boardToFen(
        realBoard,
        enemySide,
      ).split(' ').take(2).join(' ');
      if (historyKeys.contains(nextKey)) {
        score -= 55.0;
      }

      score += rng.nextDouble() * 0.4;

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  static const List<PieceType> customizableTypes = [
    PieceType.chariot,
    PieceType.cannon,
    PieceType.horse,
    PieceType.elephant,
    PieceType.advisor,
    PieceType.soldier,
  ];
}
