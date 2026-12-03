import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

class MoveValidator {
  /// Lấy tất cả các ô đích hợp lệ (0..89) cho quân cờ tại [fromIndex]
  static List<int> getValidMoves(List<Piece?> board, int fromIndex) {
    final piece = board[fromIndex];
    if (piece == null) return [];

    final pseudoMoves = _getPseudoLegalMoves(board, fromIndex, piece);
    final validMoves = <int>[];

    for (final toIndex in pseudoMoves) {
      // Giả lập đi thử
      final nextBoard = List<Piece?>.from(board);
      nextBoard[toIndex] = piece;
      nextBoard[fromIndex] = null;

      // Chỉ giữ lại nước đi nếu không làm Tướng phe mình bị chiếu
      if (!isKingInCheck(nextBoard, piece.side)) {
        validMoves.add(toIndex);
      }
    }

    return validMoves;
  }

  /// Kiểm tra phe [side] có đang bị chiếu tướng (hoặc lộ mặt tướng) hay không
  static bool isKingInCheck(List<Piece?> board, Side side) {
    int? myKingIndex;
    int? enemyKingIndex;

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.type == PieceType.general) {
        if (p.side == side) {
          myKingIndex = i;
        } else {
          enemyKingIndex = i;
        }
      }
    }

    if (myKingIndex == null || enemyKingIndex == null) return true;

    // 1. Kiểm tra luật chống mặt tướng (2 Tướng cùng cột và không có quân cản)
    final myCol = myKingIndex % BoardConstants.cols;
    final enemyCol = enemyKingIndex % BoardConstants.cols;
    if (myCol == enemyCol) {
      final startRow = (myKingIndex ~/ BoardConstants.cols);
      final endRow = (enemyKingIndex ~/ BoardConstants.cols);
      final minR = startRow < endRow ? startRow : endRow;
      final maxR = startRow > endRow ? startRow : endRow;

      bool hasBlocker = false;
      for (int r = minR + 1; r < maxR; r++) {
        if (board[r * BoardConstants.cols + myCol] != null) {
          hasBlocker = true;
          break;
        }
      }
      if (!hasBlocker) return true; // Lộ mặt tướng!
    }

    // 2. Kiểm tra xem có quân địch nào ăn được Tướng mình ở lượt tiếp theo không
    final enemySide = side == Side.red ? Side.black : Side.red;
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.side == enemySide) {
        final enemyMoves = _getPseudoLegalMoves(board, i, p);
        if (enemyMoves.contains(myKingIndex)) {
          return true;
        }
      }
    }

    return false;
  }

  /// Kiểm tra phe [side] đã bị chiếu bí (hoặc hết nước đi) chưa
  static bool isCheckmate(List<Piece?> board, Side side) {
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.side == side) {
        if (getValidMoves(board, i).isNotEmpty) {
          return false; // Vẫn còn ít nhất 1 nước đi cứu được
        }
      }
    }
    return true;
  }

  /// Tính các nước đi theo quy tắc hình học của từng loại quân
  static List<int> _getPseudoLegalMoves(
    List<Piece?> board,
    int from,
    Piece piece,
  ) {
    final row = from ~/ BoardConstants.cols;
    final col = from % BoardConstants.cols;
    final moves = <int>[];

    void addIfValid(int r, int c) {
      if (r < 0 ||
          r >= BoardConstants.rows ||
          c < 0 ||
          c >= BoardConstants.cols) {
        return;
      }
      final targetIndex = r * BoardConstants.cols + c;
      final targetPiece = board[targetIndex];
      if (targetPiece == null || targetPiece.side != piece.side) {
        moves.add(targetIndex);
      }
    }

    switch (piece.type) {
      case PieceType.general:
        const dirs = [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
        ];
        for (final d in dirs) {
          final nr = row + d[0];
          final nc = col + d[1];
          if (_isInPalace(nr, nc, piece.side)) {
            addIfValid(nr, nc);
          }
        }
        break;

      case PieceType.advisor:
        const dirs = [
          [-1, -1],
          [-1, 1],
          [1, -1],
          [1, 1],
        ];
        for (final d in dirs) {
          final nr = row + d[0];
          final nc = col + d[1];
          if (_isInPalace(nr, nc, piece.side)) {
            addIfValid(nr, nc);
          }
        }
        break;

      case PieceType.elephant:
        const dirs = [
          [-2, -2],
          [-2, 2],
          [2, -2],
          [2, 2],
        ];
        for (final d in dirs) {
          final nr = row + d[0];
          final nc = col + d[1];
          // Tượng không được qua sông
          if (piece.side == Side.red && nr < 5) continue;
          if (piece.side == Side.black && nr > 4) continue;

          if (nr >= 0 &&
              nr < BoardConstants.rows &&
              nc >= 0 &&
              nc < BoardConstants.cols) {
            // Kiểm tra mắt tượng (ô ở giữa đường chéo)
            final eyeR = row + d[0] ~/ 2;
            final eyeC = col + d[1] ~/ 2;
            if (board[eyeR * BoardConstants.cols + eyeC] == null) {
              addIfValid(nr, nc);
            }
          }
        }
        break;

      case PieceType.horse:
        // [bước đi hàng, bước đi cột, ô cản hàng, ô cản cột]
        const horseSteps = [
          [-2, -1, -1, 0],
          [-2, 1, -1, 0],
          [2, -1, 1, 0],
          [2, 1, 1, 0],
          [-1, -2, 0, -1],
          [1, -2, 0, -1],
          [-1, 2, 0, 1],
          [1, 2, 0, 1],
        ];

        for (final s in horseSteps) {
          final nr = row + s[0];
          final nc = col + s[1];
          final legR = row + s[2];
          final legC = col + s[3];
          if (nr >= 0 &&
              nr < BoardConstants.rows &&
              nc >= 0 &&
              nc < BoardConstants.cols) {
            // Kiểm tra cản mã
            if (board[legR * BoardConstants.cols + legC] == null) {
              addIfValid(nr, nc);
            }
          }
        }
        break;

      case PieceType.chariot:
        const dirs = [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
        ];
        for (final d in dirs) {
          int nr = row + d[0];
          int nc = col + d[1];
          while (nr >= 0 &&
              nr < BoardConstants.rows &&
              nc >= 0 &&
              nc < BoardConstants.cols) {
            final idx = nr * BoardConstants.cols + nc;
            if (board[idx] == null) {
              moves.add(idx);
            } else {
              if (board[idx]!.side != piece.side) {
                moves.add(idx); // Ăn quân địch rồi dừng
              }
              break;
            }
            nr += d[0];
            nc += d[1];
          }
        }
        break;

      case PieceType.cannon:
        const dirs = [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
        ];
        for (final d in dirs) {
          int nr = row + d[0];
          int nc = col + d[1];
          bool hasMount = false; // Đã gặp ngòi pháo chưa
          while (nr >= 0 &&
              nr < BoardConstants.rows &&
              nc >= 0 &&
              nc < BoardConstants.cols) {
            final idx = nr * BoardConstants.cols + nc;
            if (!hasMount) {
              if (board[idx] == null) {
                moves.add(idx);
              } else {
                hasMount = true; // Gặp quân đầu tiên làm ngòi
              }
            } else {
              if (board[idx] != null) {
                if (board[idx]!.side != piece.side) {
                  moves.add(idx); // Ăn quân sau ngòi rồi dừng
                }
                break;
              }
            }
            nr += d[0];
            nc += d[1];
          }
        }
        break;

      case PieceType.soldier:
        final forward = piece.side == Side.red ? -1 : 1;
        addIfValid(row + forward, col); // Đi thẳng

        // Đã qua sông thì được đi ngang
        final crossedRiver = piece.side == Side.red ? row <= 4 : row >= 5;
        if (crossedRiver) {
          addIfValid(row, col - 1);
          addIfValid(row, col + 1);
        }
        break;
    }

    return moves;
  }

  /// Kiểm tra tọa độ có nằm trong Cửu Cung không
  static bool _isInPalace(int r, int c, Side side) {
    if (c < 3 || c > 5) return false;
    if (side == Side.red) return r >= 7 && r <= 9;
    return r >= 0 && r <= 2;
  }
}
