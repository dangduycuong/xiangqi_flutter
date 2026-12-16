import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/piece_movement_rules.dart';

class MoveValidator {
  static bool _canMoveFullBoard(Piece piece, int index) {
    if (piece.isFaceDown || piece.type == PieceType.general) return false;
    // Chỉ cho phép Sĩ/Tượng đi toàn bàn cờ trong chế độ Cờ Úp (quân có disguiseType != null)
    return piece.disguiseType != null;
  }

  /// Lấy tất cả các ô đích hợp lệ (0..89) cho quân cờ tại [fromIndex].
  static List<int> getValidMoves(List<Piece?> board, int fromIndex) {
    final piece = board[fromIndex];
    if (piece == null) return [];

    final movementPiece = Piece(
      side: piece.side,
      type: piece.effectiveMovementType,
    );

    final pseudoMoves = PieceMovementRules.getPseudoLegalMoves(
      board,
      fromIndex,
      movementPiece,
      allowFullBoardAdvisorElephant: _canMoveFullBoard(piece, fromIndex),
    );
    final validMoves = <int>[];

    for (final toIndex in pseudoMoves) {
      final nextBoard = List<Piece?>.from(board);
      nextBoard[toIndex] = piece;
      nextBoard[fromIndex] = null;

      if (!isKingInCheck(nextBoard, piece.side)) {
        validMoves.add(toIndex);
      }
    }

    return validMoves;
  }

  /// Kiểm tra phe [side] có đang bị chiếu tướng (hoặc lộ mặt tướng) hay không.
  static bool isKingInCheck(List<Piece?> board, Side side) {
    int? myKingIndex;
    int? enemyKingIndex;

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.type == PieceType.general && p.disguiseType == null) {
        if (p.side == side) {
          myKingIndex = i;
        } else {
          enemyKingIndex = i;
        }
      }
    }

    if (myKingIndex == null || enemyKingIndex == null) return true;

    if (_areKingsFacingEachOther(board, myKingIndex, enemyKingIndex)) {
      return true;
    }

    final enemySide = side == Side.red ? Side.black : Side.red;
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.side == enemySide) {
        final movementPiece = Piece(
          side: p.side,
          type: p.effectiveMovementType,
        );

        final enemyMoves = PieceMovementRules.getPseudoLegalMoves(
          board,
          i,
          movementPiece,
          allowFullBoardAdvisorElephant: _canMoveFullBoard(p, i),
        );
        if (enemyMoves.contains(myKingIndex)) {
          return true;
        }
      }
    }

    return false;
  }

  /// Kiểm tra phe [side] đã bị chiếu bí (hoặc hết nước đi) chưa.
  static bool isCheckmate(List<Piece?> board, Side side) {
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.side == side) {
        if (getValidMoves(board, i).isNotEmpty) {
          return false;
        }
      }
    }
    return true;
  }

  /// Kiểm tra luật chống mặt tướng (2 Tướng cùng cột và không có quân cản).
  static bool _areKingsFacingEachOther(
    List<Piece?> board,
    int myKingIndex,
    int enemyKingIndex,
  ) {
    final myCol = myKingIndex % BoardConstants.cols;
    final enemyCol = enemyKingIndex % BoardConstants.cols;
    if (myCol != enemyCol) return false;

    final startRow = myKingIndex ~/ BoardConstants.cols;
    final endRow = enemyKingIndex ~/ BoardConstants.cols;
    final minR = startRow < endRow ? startRow : endRow;
    final maxR = startRow > endRow ? startRow : endRow;

    for (int r = minR + 1; r < maxR; r++) {
      if (board[r * BoardConstants.cols + myCol] != null) {
        return false;
      }
    }
    return true;
  }
}
