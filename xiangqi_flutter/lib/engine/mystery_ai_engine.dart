import 'dart:isolate';

import 'package:xiangqi_flutter/core/utils/mystery_board_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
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
