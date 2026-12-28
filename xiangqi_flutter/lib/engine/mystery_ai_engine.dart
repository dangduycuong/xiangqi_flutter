import 'package:xiangqi_flutter/core/constants/board_constants.dart';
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

    if (cppMove != null &&
        MoveValidator.getValidMoves(board, cppMove.from).contains(cppMove.to)) {
      return cppMove;
    }

    for (int from = 0; from < BoardConstants.totalSquares; from++) {
      if (board[from]?.side != side) continue;
      final targets = MoveValidator.getValidMoves(board, from);
      if (targets.isNotEmpty) {
        return Move(from: from, to: targets.first);
      }
    }
    return null;
  }
}
