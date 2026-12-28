import 'dart:isolate';

import 'package:xiangqi_flutter/core/utils/mystery_board_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/jieqi_cpp_engine.dart';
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
      isNewGame: fenHistory.length <= 1,
    );

    if (cppMove != null) {
      final validTargets = MoveValidator.getValidMoves(board, cppMove.from);
      if (validTargets.contains(cppMove.to)) {
        return cppMove;
      }
    }

    final boardCopy = List<Piece?>.from(board);
    final historyCopy = List<String>.from(fenHistory);
    return Isolate.run(
      () => MysteryBoardHelper.pickSmartMysteryMove(
        boardCopy,
        side,
        difficulty: difficulty,
        fenHistory: historyCopy,
      ),
    );
  }
}
