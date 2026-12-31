import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';

class UcciConverter {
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
    final row = 9 - int.parse(square.substring(1));
    return row * BoardConstants.cols + col;
  }

  /// Dịch nước đi từ Pikafish UCCI (hàng 0..9, vd: "h2e2") thành Move
  static Move ucciToMove(String ucciMove) {
    final from = ucciSquareToIndex(ucciMove.substring(0, 2));
    final to = ucciSquareToIndex(ucciMove.substring(2, 4));
    return Move(from: from, to: to);
  }

  /// Chuyển tọa độ Fairy-Stockfish UCI (hàng 1..10, vd: "a10b9") sang index
  static int fairySquareToIndex(String square) {
    final col = square.codeUnitAt(0) - 'a'.codeUnitAt(0);
    final row = 10 - int.parse(square.substring(1));
    return row * BoardConstants.cols + col;
  }

  /// Dịch nước đi từ Fairy-Stockfish UCI (hàng 1..10, vd: "a10b9") thành Move
  static Move? fairyUciToMove(String uciMove) {
    final m = RegExp(r'^([a-i](?:10|[1-9]))([a-i](?:10|[1-9]))$').firstMatch(uciMove);
    if (m == null) return null;
    final from = fairySquareToIndex(m.group(1)!);
    final to = fairySquareToIndex(m.group(2)!);
    return Move(from: from, to: to);
  }

  static String indexToFairySquare(int index) {
    final row = index ~/ BoardConstants.cols;
    final col = index % BoardConstants.cols;
    return "${String.fromCharCode(97 + col)}${10 - row}";
  }
  static String moveToFairyUci(Move m) =>
      "${indexToFairySquare(m.from)}${indexToFairySquare(m.to)}";

  /// Chuyển đổi đối tượng Move (from, to) sang chuỗi UCCI (ví dụ: h2e2)
  static String moveToUcci(Move move) {
    final fromSquare = indexToUcciSquare(move.from);
    final toSquare = indexToUcciSquare(move.to);
    return '$fromSquare$toSquare';
  }
}
