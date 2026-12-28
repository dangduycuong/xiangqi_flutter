import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

class JieqiFenConverter {
  static String _hiddenChar(Piece piece) {
    final char = switch (piece.effectiveMovementType) {
      PieceType.soldier => 'u',
      PieceType.horse => 'v',
      PieceType.elephant => 'w',
      PieceType.advisor => 'x',
      PieceType.chariot => 'y',
      PieceType.cannon => 'z',
      PieceType.general => 'k',
    };
    return piece.side == Side.red ? char.toUpperCase() : char;
  }

  static String boardToJieqiFen(List<Piece?> board, Side sideToMove) {
    final buffer = StringBuffer();

    for (int r = 0; r < BoardConstants.rows; r++) {
      int emptyCount = 0;
      for (int c = 0; c < BoardConstants.cols; c++) {
        final piece = board[r * BoardConstants.cols + c];
        if (piece == null) {
          emptyCount++;
          continue;
        }
        if (emptyCount > 0) {
          buffer.write(emptyCount);
          emptyCount = 0;
        }
        buffer.write(piece.isFaceDown ? _hiddenChar(piece) : piece.fenChar);
      }
      if (emptyCount > 0) {
        buffer.write(emptyCount);
      }
      if (r < BoardConstants.rows - 1) {
        buffer.write('/');
      }
    }

    buffer.write(sideToMove == Side.red ? ' w - - 0 1' : ' b - - 0 1');
    return buffer.toString();
  }
}
