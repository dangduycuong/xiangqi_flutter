import 'dart:isolate';
import 'dart:math';

import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/domain/rules/piece_movement_rules.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

class MysteryAiEngine {
  static Future<Move?> findBestMove({
    required List<Piece?> board,
    required Side side,
    required AiDifficulty difficulty,
    List<String> fenHistory = const [],
  }) async {
    final boardCopy = List<Piece?>.from(board);
    final historyCopy = List<String>.from(fenHistory);
    final rankIndex = AiDifficulty.values.indexOf(difficulty);

    final (maxDepth, timeBudgetMs, noiseRange) = switch (rankIndex) {
      0 => (2, 250, 14.0), // Cấp 1: Dễ
      1 => (3, 500, 5.0), // Cấp 2: Trung bình
      2 => (4, 1000, 1.5), // Cấp 3: Khá
      3 => (5, 1800, 0.0), // Cấp 4: Cao thủ
      _ => (6, 2800, 0.0), // Cấp 5: Kỳ vương / Gợi ý
    };

    return Isolate.run(
      () => _SearchWorker(
        rootSide: side,
        maxDepth: maxDepth,
        timeBudgetMs: timeBudgetMs,
        noiseRange: noiseRange,
        fenHistory: historyCopy,
      ).search(boardCopy),
    );
  }
}

class _SearchWorker {
  final Side rootSide;
  final int maxDepth;
  final int timeBudgetMs;
  final double noiseRange;
  final Set<String> _historyBoardKeys;
  final Stopwatch _timer = Stopwatch();
  final Map<int, _TtEntry> _tt = {};
  final Random _rng = Random();
  bool _isTimeout = false;
  int _nodes = 0;

  _SearchWorker({
    required this.rootSide,
    required this.maxDepth,
    required this.timeBudgetMs,
    this.noiseRange = 0.0,
    List<String> fenHistory = const [],
  }) : _historyBoardKeys = fenHistory
           .map((fen) => fen.split(' ').take(2).join(' '))
           .toSet();

  String _boardKey(List<Piece?> board, Side nextTurn) {
    final fen = FenHelper.boardToFen(board, nextTurn);
    return fen.split(' ').take(2).join(' ');
  }

  Move? search(List<Piece?> board) {
    _timer.start();
    final rootMoves = _generateLegalMoves(board, rootSide);
    if (rootMoves.isEmpty) return null;
    if (rootMoves.length == 1) return rootMoves.first;

    Move? bestMove = rootMoves.first;
    final expectedHiddenVal = _calcExpectedHiddenValues(board);
    final nextSide = rootSide == Side.red ? Side.black : Side.red;

    final repeatedMoves = <Move>{};
    for (final move in rootMoves) {
      final realAfterBoard = List<Piece?>.from(board);
      final moving = realAfterBoard[move.from]!;
      realAfterBoard[move.to] = moving.isFaceDown
          ? moving.copyWith(isFaceDown: false)
          : moving;
      realAfterBoard[move.from] = null;

      final key = _boardKey(realAfterBoard, nextSide);
      if (_historyBoardKeys.contains(key)) {
        repeatedMoves.add(move);
      }
    }

    for (int depth = 1; depth <= maxDepth; depth++) {
      Move? currentBest;
      double bestScore = -999999.0;
      double alpha = -999999.0;
      const double beta = 999999.0;

      rootMoves.sort((a, b) {
        final aRep = repeatedMoves.contains(a);
        final bRep = repeatedMoves.contains(b);
        if (aRep != bRep) return aRep ? 1 : -1;
        if (a == bestMove) return -1;
        if (b == bestMove) return 1;
        return _moveOrderScore(
          board,
          b,
          expectedHiddenVal,
        ).compareTo(_moveOrderScore(board, a, expectedHiddenVal));
      });

      final rootHash = _computeBoardHash(board, rootSide);

      for (final move in rootMoves) {
        final nextBoard = _applySimMove(board, move);
        final pathHashes = <int>{rootHash};

        double score = -_negaMax(
          nextBoard,
          depth - 1,
          -beta,
          -alpha,
          nextSide,
          expectedHiddenVal,
          1,
          pathHashes,
        );

        if (_isTimeout) break;

        if (repeatedMoves.contains(move)) {
          final isCheckingEnemy = MoveValidator.isKingInCheck(
            nextBoard,
            nextSide,
          );
          score -= isCheckingEnemy ? 600.0 : 350.0;
        }

        if (noiseRange > 0 && depth == maxDepth) {
          score += (_rng.nextDouble() - 0.5) * noiseRange;
        }

        if (score > bestScore) {
          bestScore = score;
          currentBest = move;
        }
        if (score > alpha) {
          alpha = score;
        }
      }

      if (_isTimeout) break;
      if (currentBest != null) {
        bestMove = currentBest;
      }
      if (bestScore > 40000.0) break;
    }

    return bestMove;
  }

  double _negaMax(
    List<Piece?> board,
    int depth,
    double alpha,
    double beta,
    Side side,
    Map<Side, double> hiddenValues,
    int ply,
    Set<int> pathHashes,
  ) {
    if ((++_nodes & 1023) == 0 && _timer.elapsedMilliseconds >= timeBudgetMs) {
      _isTimeout = true;
      return 0.0;
    }

    final hash = _computeBoardHash(board, side);
    if (pathHashes.contains(hash)) {
      return side == rootSide ? -500.0 + ply : 500.0 - ply;
    }

    final ttHit = _tt[hash];
    if (ttHit != null && ttHit.depth >= depth) {
      if (ttHit.flag == 0) return ttHit.score;
      if (ttHit.flag == -1 && ttHit.score > alpha) alpha = ttHit.score;
      if (ttHit.flag == 1 && ttHit.score < beta) beta = ttHit.score;
      if (alpha >= beta) return ttHit.score;
    }

    if (depth <= 0) {
      return _quiescence(board, alpha, beta, side, hiddenValues, 0);
    }

    final moves = _generateLegalMoves(board, side);
    if (moves.isEmpty) {
      return -50000.0 + ply;
    }

    moves.sort(
      (a, b) => _moveOrderScore(
        board,
        b,
        hiddenValues,
      ).compareTo(_moveOrderScore(board, a, hiddenValues)),
    );

    final origAlpha = alpha;
    double best = -999999.0;
    final nextSide = side == Side.red ? Side.black : Side.red;
    pathHashes.add(hash);

    for (final move in moves) {
      final nextBoard = _applySimMove(board, move);
      final score = -_negaMax(
        nextBoard,
        depth - 1,
        -beta,
        -alpha,
        nextSide,
        hiddenValues,
        ply + 1,
        pathHashes,
      );
      if (_isTimeout) {
        pathHashes.remove(hash);
        return 0.0;
      }

      if (score > best) best = score;
      if (score > alpha) alpha = score;
      if (alpha >= beta) break;
    }

    pathHashes.remove(hash);

    if (_tt.length < 60000) {
      final flag = best <= origAlpha ? 1 : (best >= beta ? -1 : 0);
      _tt[hash] = _TtEntry(depth: depth, score: best, flag: flag);
    }
    return best;
  }

  double _quiescence(
    List<Piece?> board,
    double alpha,
    double beta,
    Side side,
    Map<Side, double> hiddenValues,
    int qDepth,
  ) {
    if ((++_nodes & 1023) == 0 && _timer.elapsedMilliseconds >= timeBudgetMs) {
      _isTimeout = true;
      return 0.0;
    }

    final inCheck = MoveValidator.isKingInCheck(board, side);

    if (inCheck && qDepth < 2) {
      final evasions = _generateLegalMoves(board, side);
      if (evasions.isEmpty) {
        return -50000.0 + qDepth;
      }
      final nextSide = side == Side.red ? Side.black : Side.red;
      for (final move in evasions) {
        final nextBoard = _applySimMove(board, move);
        final score = -_quiescence(
          nextBoard,
          -beta,
          -alpha,
          nextSide,
          hiddenValues,
          qDepth + 1,
        );
        if (_isTimeout) return 0.0;
        if (score >= beta) return beta;
        if (score > alpha) alpha = score;
      }
      return alpha;
    }

    final standPat = _evaluate(board, side, hiddenValues);
    if (qDepth >= 6) return standPat;
    if (standPat >= beta) return beta;
    if (standPat > alpha) alpha = standPat;

    final tacticalMoves = _generateLegalMoves(
      board,
      side,
      capturesOnly: true,
      includeChecks: qDepth == 0,
    );
    tacticalMoves.sort(
      (a, b) => _moveOrderScore(
        board,
        b,
        hiddenValues,
      ).compareTo(_moveOrderScore(board, a, hiddenValues)),
    );

    final nextSide = side == Side.red ? Side.black : Side.red;
    for (final move in tacticalMoves) {
      final nextBoard = _applySimMove(board, move);
      final score = -_quiescence(
        nextBoard,
        -beta,
        -alpha,
        nextSide,
        hiddenValues,
        qDepth + 1,
      );
      if (_isTimeout) return 0.0;
      if (score >= beta) return beta;
      if (score > alpha) alpha = score;
    }

    return alpha;
  }

  double _evaluate(
    List<Piece?> board,
    Side side,
    Map<Side, double> hiddenValues,
  ) {
    double myScore = 0.0;
    double enemyScore = 0.0;
    int myDefenders = 0;
    int enemyDefenders = 0;

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null) continue;
      final row = i ~/ BoardConstants.cols;
      final col = i % BoardConstants.cols;
      final relRow = p.side == Side.red ? (9 - row) : row;

      double val;
      if (p.isFaceDown) {
        val = (hiddenValues[p.side] ?? 36.0) + relRow * 0.6;
      } else if (p.disguiseType == null && p.type != PieceType.general) {
        val = (hiddenValues[p.side] ?? 36.0) + 2.5 + relRow * 0.8;
      } else {
        val = _revealedPiecePositionalValue(p.type, relRow, col);
        if (p.type == PieceType.advisor || p.type == PieceType.elephant) {
          if (p.side == side) {
            myDefenders++;
          } else {
            enemyDefenders++;
          }
        }
      }

      if (p.side == side) {
        myScore += val;
      } else {
        enemyScore += val;
      }
    }

    if (myDefenders >= 2) myScore += 10.0;
    if (enemyDefenders >= 2) enemyScore += 10.0;

    return myScore - enemyScore;
  }

  double _revealedPiecePositionalValue(PieceType type, int relRow, int col) {
    final centerDist = (col - 4).abs();
    return switch (type) {
      PieceType.general => 10000.0 - centerDist * 3.0 - relRow * 3.0,
      PieceType.chariot => 98.0 + relRow * 1.5 + (4 - centerDist) * 1.4,
      PieceType.cannon =>
        52.0 + (4 - centerDist) * 2.2 + (relRow >= 4 ? 4.0 : 0.0),
      PieceType.horse => 46.0 + relRow * 1.3 + (4 - centerDist) * 1.6,
      PieceType.advisor => 30.0 + relRow * 1.2 + (4 - centerDist) * 1.2,
      PieceType.elephant => 29.0 + relRow * 1.0 + (4 - centerDist) * 1.0,
      PieceType.soldier =>
        relRow >= 5
            ? (28.0 + (relRow - 5) * 2.8 + (4 - centerDist) * 2.0)
            : (14.0 + relRow * 0.8),
    };
  }

  Map<Side, double> _calcExpectedHiddenValues(List<Piece?> board) {
    const double initialPoolTotal = 580.0;
    const int initialHiddenCount = 15;

    final result = <Side, double>{};
    for (final s in [Side.red, Side.black]) {
      double revealedSum = 0.0;
      int revealedCount = 0;
      int stillHiddenCount = 0;

      for (final p in board) {
        if (p == null || p.side != s || p.type == PieceType.general) continue;
        if (p.isFaceDown) {
          stillHiddenCount++;
        } else {
          revealedCount++;
          revealedSum += switch (p.type) {
            PieceType.chariot => 98.0,
            PieceType.cannon => 52.0,
            PieceType.horse => 46.0,
            PieceType.advisor => 30.0,
            PieceType.elephant => 29.0,
            PieceType.soldier => 15.0,
            PieceType.general => 0.0,
          };
        }
      }

      final remainingCount = max(1, initialHiddenCount - revealedCount);
      final remainingTotal = max(120.0, initialPoolTotal - revealedSum);
      final avg = (remainingTotal / remainingCount).clamp(24.0, 64.0);
      result[s] = stillHiddenCount > 0 ? avg : 36.0;
    }
    return result;
  }

  double _moveOrderScore(
    List<Piece?> board,
    Move move,
    Map<Side, double> hiddenValues,
  ) {
    double score = 0.0;
    final moving = board[move.from]!;
    final target = board[move.to];
    if (target != null) {
      final victimVal = target.isFaceDown
          ? (hiddenValues[target.side] ?? 36.0)
          : _revealedPiecePositionalValue(target.type, 5, 4);
      final attackerVal = moving.isFaceDown
          ? (hiddenValues[moving.side] ?? 36.0)
          : _revealedPiecePositionalValue(moving.type, 5, 4);
      score += 1000.0 + victimVal * 10.0 - attackerVal;
    }
    if (moving.isFaceDown) {
      score += 45.0;
    }
    return score;
  }

  List<Piece?> _applySimMove(List<Piece?> board, Move move) {
    final next = List<Piece?>.from(board);
    final moving = next[move.from]!;
    if (moving.isFaceDown) {
      next[move.to] = Piece(
        side: moving.side,
        type: PieceType.soldier,
        isFaceDown: false,
        disguiseType: null,
      );
    } else {
      next[move.to] = moving;
    }
    next[move.from] = null;
    return next;
  }

  List<Move> _generateLegalMoves(
    List<Piece?> board,
    Side side, {
    bool capturesOnly = false,
    bool includeChecks = false,
  }) {
    final moves = <Move>[];
    final enemySide = side == Side.red ? Side.black : Side.red;

    for (int from = 0; from < BoardConstants.totalSquares; from++) {
      final p = board[from];
      if (p == null || p.side != side) continue;

      final movementPiece = Piece(side: p.side, type: p.effectiveMovementType);
      final isRevealedMystery = !p.isFaceDown && p.disguiseType != null;
      final pseudo = PieceMovementRules.getPseudoLegalMoves(
        board,
        from,
        movementPiece,
        allowFullBoardAdvisorElephant: isRevealedMystery,
      );

      for (final to in pseudo) {
        final isCapture = board[to] != null;
        if (capturesOnly && !isCapture && !includeChecks) continue;

        final next = List<Piece?>.from(board);
        next[to] = p.isFaceDown
            ? Piece(
                side: p.side,
                type: PieceType.soldier,
                isFaceDown: false,
                disguiseType: null,
              )
            : p;
        next[from] = null;

        if (MoveValidator.isKingInCheck(next, side)) continue;

        if (capturesOnly && !isCapture && includeChecks) {
          if (!MoveValidator.isKingInCheck(next, enemySide)) continue;
        }

        moves.add(Move(from: from, to: to));
      }
    }
    return moves;
  }

  int _computeBoardHash(List<Piece?> board, Side side) {
    int h = side == Side.red ? 17 : 31;
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null) continue;
      final int stateCode;
      if (p.isFaceDown) {
        stateCode = 50 + (p.disguiseType?.index ?? 0);
      } else if (p.disguiseType == null && p.type != PieceType.general) {
        stateCode = 80;
      } else {
        stateCode = p.type.index + 1;
      }
      final code = (p.side.index + 1) * 100 + stateCode;
      h = (h * 37 + i * 13 + code) & 0x7FFFFFFF;
    }
    return h;
  }
}

class _TtEntry {
  final int depth;
  final double score;
  final int flag;
  const _TtEntry({
    required this.depth,
    required this.score,
    required this.flag,
  });
}
