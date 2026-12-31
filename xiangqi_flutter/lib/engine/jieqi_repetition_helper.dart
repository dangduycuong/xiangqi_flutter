import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/ucci_converter.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';

class JieqiRepetitionHelper {
  static List<Move> getNonRepeatingMoves(
    List<Piece?> board,
    Side side,
    List<String> fenHistory,
  ) {
    final nextSide = side == Side.red ? Side.black : Side.red;
    final seenBoards = fenHistory.map((f) => f.split(' ')[0]).toSet();
    final safeMoves = <Move>[];

    for (int from = 0; from < BoardConstants.totalSquares; from++) {
      final p = board[from];
      if (p == null || p.side != side) continue;
      final revealed = p.isFaceDown ? p.copyWith(isFaceDown: false) : p;
      for (final to in MoveValidator.getValidMoves(board, from)) {
        final nextBoard = [...board];
        nextBoard[to] = revealed;
        nextBoard[from] = null;
        final nextPart = FenHelper.boardToFen(nextBoard, nextSide).split(' ')[0];
        if (!seenBoards.contains(nextPart)) {
          safeMoves.add(Move(from: from, to: to));
        }
      }
    }
    return safeMoves;
  }

  static List<String> getNonRepeatingFairyUciMoves(
    List<Piece?> board,
    Side side,
    List<String> fenHistory,
  ) => getNonRepeatingMoves(board, side, fenHistory)
      .map(UcciConverter.moveToFairyUci)
      .toList();
}
