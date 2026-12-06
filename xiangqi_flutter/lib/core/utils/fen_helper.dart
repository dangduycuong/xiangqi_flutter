import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';

enum BoardValidationError {
  missingGenerals,
  invalidPieceCount,
  invalidPiecePosition,
  facingGenerals,
  opponentInCheck,
  noValidMoves,
}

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

  /// Kiểm tra toàn diện tính hợp lệ của bàn cờ trước khi lưu hoặc gửi xuống Pikafish
  static BoardValidationError? validateBoard(
    List<Piece?> board,
    Side currentTurn,
  ) {
    int redGeneralPos = -1;
    int blackGeneralPos = -1;

    final counts = <String, int>{};

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null) continue;

      final key = '${p.side.name}_${p.type.name}';
      counts[key] = (counts[key] ?? 0) + 1;

      final r = i ~/ BoardConstants.cols;
      final c = i % BoardConstants.cols;

      switch (p.type) {
        case PieceType.general:
          if (p.side == Side.red) {
            if (redGeneralPos != -1)
              return BoardValidationError.invalidPieceCount;
            if (r < 7 || r > 9 || c < 3 || c > 5) {
              return BoardValidationError.invalidPiecePosition;
            }
            redGeneralPos = i;
          } else {
            if (blackGeneralPos != -1)
              return BoardValidationError.invalidPieceCount;
            if (r < 0 || r > 2 || c < 3 || c > 5) {
              return BoardValidationError.invalidPiecePosition;
            }
            blackGeneralPos = i;
          }
          break;

        case PieceType.advisor:
          if ((counts[key] ?? 0) > 2)
            return BoardValidationError.invalidPieceCount;
          const redAdvisorSquares = {66, 68, 76, 84, 86};
          const blackAdvisorSquares = {3, 5, 13, 21, 23};
          if (p.side == Side.red && !redAdvisorSquares.contains(i)) {
            return BoardValidationError.invalidPiecePosition;
          }
          if (p.side == Side.black && !blackAdvisorSquares.contains(i)) {
            return BoardValidationError.invalidPiecePosition;
          }
          break;

        case PieceType.elephant:
          if ((counts[key] ?? 0) > 2)
            return BoardValidationError.invalidPieceCount;
          const redElephantSquares = {47, 51, 63, 67, 71, 83, 87};
          const blackElephantSquares = {2, 6, 18, 22, 26, 38, 42};
          if (p.side == Side.red && !redElephantSquares.contains(i)) {
            return BoardValidationError.invalidPiecePosition;
          }
          if (p.side == Side.black && !blackElephantSquares.contains(i)) {
            return BoardValidationError.invalidPiecePosition;
          }
          break;

        case PieceType.horse:
        case PieceType.chariot:
        case PieceType.cannon:
          if ((counts[key] ?? 0) > 2)
            return BoardValidationError.invalidPieceCount;
          break;

        case PieceType.soldier:
          if ((counts[key] ?? 0) > 5)
            return BoardValidationError.invalidPieceCount;
          if (p.side == Side.red) {
            if (r > 6) return BoardValidationError.invalidPiecePosition;
            if (r >= 5 && c % 2 != 0) {
              return BoardValidationError.invalidPiecePosition;
            }
          } else {
            if (r < 3) return BoardValidationError.invalidPiecePosition;
            if (r <= 4 && c % 2 != 0) {
              return BoardValidationError.invalidPiecePosition;
            }
          }
          break;
      }
    }

    if (redGeneralPos == -1 || blackGeneralPos == -1) {
      return BoardValidationError.missingGenerals;
    }

    // Kiểm tra lộ mặt Tướng
    final redCol = redGeneralPos % BoardConstants.cols;
    final blackCol = blackGeneralPos % BoardConstants.cols;
    if (redCol == blackCol) {
      bool hasBlocker = false;
      final startRow = (blackGeneralPos ~/ BoardConstants.cols) + 1;
      final endRow = redGeneralPos ~/ BoardConstants.cols;
      for (int r = startRow; r < endRow; r++) {
        if (board[r * BoardConstants.cols + redCol] != null) {
          hasBlocker = true;
          break;
        }
      }
      if (!hasBlocker) return BoardValidationError.facingGenerals;
    }

    // Bên KHÔNG tới lượt đi không được phép đang bị chiếu tướng
    final opponentSide = currentTurn == Side.red ? Side.black : Side.red;
    if (MoveValidator.isKingInCheck(board, opponentSide)) {
      return BoardValidationError.opponentInCheck;
    }

    // Bên tới lượt đi phải còn ít nhất 1 nước đi hợp lệ (chưa bị chiếu bí / hết nước)
    if (MoveValidator.isCheckmate(board, currentTurn)) {
      return BoardValidationError.noValidMoves;
    }

    return null;
  }
}
