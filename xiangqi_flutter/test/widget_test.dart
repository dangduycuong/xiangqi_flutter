import 'package:flutter_test/flutter_test.dart';
import 'package:xiangqi_flutter/core/utils/mystery_board_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/jieqi_fen_converter.dart';
import 'package:xiangqi_flutter/engine/mystery_ai_engine.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

void main() {
  test('JieqiFenConverter encodes face-down and revealed pieces accurately', () {
    final board = MysteryBoardHelper.createShuffledMysteryBoard();
    final fen = JieqiFenConverter.boardToJieqiFen(board, Side.red);

    expect(fen, 'uuuukuuuu/9/1u5u1/u1u1u1u1u/9/9/U1U1U1U1U/1U5U1/9/UUUUKUUUU w - - 0 1');
  });

  test('MysteryAiEngine returns a legal move on mystery board', () async {
    final board = MysteryBoardHelper.createShuffledMysteryBoard();
    final move = await MysteryAiEngine.findBestMove(
      board: board,
      side: Side.black,
      difficulty: AiDifficulty.easy,
    );

    expect(move, isNotNull);
    expect(board[move!.from]?.side, Side.black);
    expect(MoveValidator.getValidMoves(board, move.from), contains(move.to));
  });
}
