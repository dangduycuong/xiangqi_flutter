import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/board_position_validator.dart';
import 'package:xiangqi_flutter/core/utils/ucci_converter.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

export 'package:xiangqi_flutter/core/utils/board_position_validator.dart';

class FenHelper {
  /// Chuyển chuỗi FEN thành mảng 90 phần tử (ô trống là null)
  static List<Piece?> fenToBoard(String fen) {
    final board = List<Piece?>.filled(BoardConstants.totalSquares, null);
    final boardPart = fen.split(' ')[0];
    final rows = boardPart.split('/');

    if (rows.length != BoardConstants.rows) {
      throw ArgumentError('Chuỗi FEN không đủ 10 hàng: $fen');
    }

    int index = 0;
    for (final row in rows) {
      for (int i = 0; i < row.length; i++) {
        final char = row[i];
        final emptyCount = int.tryParse(char);
        if (emptyCount != null) {
          index += emptyCount;
        } else {
          board[index] = Piece.fromFenChar(char);
          index++;
        }
      }
    }
    return board;
  }

  /// Chuyển mảng 90 phần tử và lượt đi hiện tại thành chuỗi FEN
  static String boardToFen(List<Piece?> board, Side currentTurn) {
    final buffer = StringBuffer();

    for (int r = 0; r < BoardConstants.rows; r++) {
      int emptyCount = 0;
      for (int c = 0; c < BoardConstants.cols; c++) {
        final piece = board[r * BoardConstants.cols + c];
        if (piece == null) {
          emptyCount++;
        } else {
          if (emptyCount > 0) {
            buffer.write(emptyCount);
            emptyCount = 0;
          }
          buffer.write(piece.fenChar);
        }
      }
      if (emptyCount > 0) {
        buffer.write(emptyCount);
      }
      if (r < BoardConstants.rows - 1) {
        buffer.write('/');
      }
    }

    final turnChar = currentTurn == Side.red ? 'w' : 'b';
    buffer.write(' $turnChar - - 0 1');
    return buffer.toString();
  }

  /// Lấy lượt đi từ chuỗi FEN
  static Side getTurnFromFen(String fen) {
    final parts = fen.split(' ');
    if (parts.length > 1 && parts[1] == 'b') {
      return Side.black;
    }
    return Side.red;
  }

  static String indexToUcciSquare(int index) =>
      UcciConverter.indexToUcciSquare(index);

  static int ucciSquareToIndex(String square) =>
      UcciConverter.ucciSquareToIndex(square);

  static Move ucciToMove(String ucciMove) => UcciConverter.ucciToMove(ucciMove);

  static String moveToUcci(Move move) => UcciConverter.moveToUcci(move);

  static BoardValidationError? validateBoard(
    List<Piece?> board,
    Side currentTurn,
  ) => BoardPositionValidator.validate(board, currentTurn);
}
