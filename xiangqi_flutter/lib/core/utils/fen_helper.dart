import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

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

  /// Chuyển đổi chỉ số mảng (0..89) sang tọa độ UCCI (vd: 82 -> "h2")
  /// Cột: a -> i (trái qua phải) | Hàng: 9 -> 0 (trên xuống dưới)
  static String indexToUcciSquare(int index) {
    final row = index ~/ BoardConstants.cols;
    final col = index % BoardConstants.cols;
    final colChar = String.fromCharCode('a'.codeUnitAt(0) + col);
    final rowChar = (9 - row).toString();
    return '$colChar$rowChar';
  }

  /// Chuyển đổi tọa độ UCCI sang chỉ số mảng (vd: "h2" -> 82)
  static int ucciSquareToIndex(String square) {
    final col = square.codeUnitAt(0) - 'a'.codeUnitAt(0);
    final row = 9 - int.parse(square[1]);
    return row * BoardConstants.cols + col;
  }

  /// Dịch nước đi từ Engine AI (vd: "h2e2") thành object Move
  static Move ucciToMove(String ucciMove) {
    final from = ucciSquareToIndex(ucciMove.substring(0, 2));
    final to = ucciSquareToIndex(ucciMove.substring(2, 4));
    return Move(from: from, to: to);
  }

  /// Chuyển đổi đối tượng Move (from, to) sang chuỗi UCCI (ví dụ: h2e2)
  static String moveToUcci(Move move) {
    final fromCol = String.fromCharCode('a'.codeUnitAt(0) + (move.from % 9));
    final fromRow = 9 - (move.from ~/ 9);
    final toCol = String.fromCharCode('a'.codeUnitAt(0) + (move.to % 9));
    final toRow = 9 - (move.to ~/ 9);
    return '$fromCol$fromRow$toCol$toRow';
  }
}
