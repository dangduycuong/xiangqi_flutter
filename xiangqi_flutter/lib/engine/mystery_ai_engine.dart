import 'package:flutter/foundation.dart';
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

    if (cppMove == null) {
      debugPrint('MysteryAiEngine ERROR: JieqiCppEngine returned null!');
      return null;
    }

    if (!MoveValidator.getValidMoves(board, cppMove.from).contains(cppMove.to)) {
      debugPrint('MysteryAiEngine ERROR: Illegal move from C++: ${cppMove.from} -> ${cppMove.to}');
      return null;
    }

    return cppMove;
  }
}
