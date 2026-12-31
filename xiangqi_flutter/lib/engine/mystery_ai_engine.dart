import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/jieqi_cpp_engine.dart';
import 'package:xiangqi_flutter/engine/jieqi_repetition_helper.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

class MysteryAiEngine {
  static Future<Move?> findBestMove({
    required List<Piece?> board,
    required Side side,
    required AiDifficulty difficulty,
    List<String> fenHistory = const [],
  }) async {
    final cppMove = await JieqiCppEngine.getBestMove(
      board: board,
      side: side,
      difficulty: difficulty,
      fenHistory: fenHistory,
    );

    if (cppMove != null &&
        MoveValidator.getValidMoves(board, cppMove.from).contains(cppMove.to)) {
      return cppMove;
    }

    debugPrint('MysteryAiEngine: Fallback move used (cppMove=$cppMove)');
    return _pickFallbackMove(board, side, fenHistory);
  }

  static Move? _pickFallbackMove(List<Piece?> board, Side side, List<String> fenHistory) {
    final safe = fenHistory.length >= 3 ? JieqiRepetitionHelper.getNonRepeatingMoves(board, side, fenHistory) : const <Move>[];
    if (safe.isNotEmpty) return safe[Random().nextInt(safe.length)];
    final legalMoves = <Move>[];
    final priorityMoves = <Move>[];

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null || p.side != side) continue;
      final targets = MoveValidator.getValidMoves(board, i);
      for (final to in targets) {
        final move = Move(from: i, to: to);
        legalMoves.add(move);
        if (board[to] != null || p.isFaceDown) {
          priorityMoves.add(move);
        }
      }
    }

    final pool = priorityMoves.isNotEmpty ? priorityMoves : legalMoves;
    if (pool.isEmpty) return null;
    return pool[Random().nextInt(pool.length)];
  }
}
