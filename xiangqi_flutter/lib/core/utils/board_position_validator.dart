import 'package:xiangqi_flutter/core/constants/board_constants.dart';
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

class BoardPositionValidator {
  static const Set<int> _redAdvisorSquares = {66, 68, 76, 84, 86};
  static const Set<int> _blackAdvisorSquares = {3, 5, 13, 21, 23};
  static const Set<int> _redElephantSquares = {47, 51, 63, 67, 71, 83, 87};
  static const Set<int> _blackElephantSquares = {2, 6, 18, 22, 26, 38, 42};

  /// Kiểm tra toàn diện tính hợp lệ của bàn cờ trước khi lưu hoặc gửi xuống Pikafish
  static BoardValidationError? validate(List<Piece?> board, Side currentTurn) {
    int redGeneralPos = -1;
    int blackGeneralPos = -1;
    final counts = <String, int>{};

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p == null) continue;

      final key = '${p.side.name}_${p.type.name}';
      final nextCount = (counts[key] ?? 0) + 1;
      counts[key] = nextCount;

      final error = _validateSinglePiece(p, i, nextCount);
      if (error != null) return error;

      if (p.type == PieceType.general) {
        if (p.side == Side.red) {
          redGeneralPos = i;
        } else {
          blackGeneralPos = i;
        }
      }
    }

    if (redGeneralPos == -1 || blackGeneralPos == -1) {
      return BoardValidationError.missingGenerals;
    }

    if (_areGeneralsFacing(board, redGeneralPos, blackGeneralPos)) {
      return BoardValidationError.facingGenerals;
    }

    final opponentSide = currentTurn == Side.red ? Side.black : Side.red;
    if (MoveValidator.isKingInCheck(board, opponentSide)) {
      return BoardValidationError.opponentInCheck;
    }

    if (MoveValidator.isCheckmate(board, currentTurn)) {
      return BoardValidationError.noValidMoves;
    }

    return null;
  }

  static BoardValidationError? _validateSinglePiece(
    Piece p,
    int index,
    int count,
  ) {
    final r = index ~/ BoardConstants.cols;
    final c = index % BoardConstants.cols;

    switch (p.type) {
      case PieceType.general:
        if (count > 1) return BoardValidationError.invalidPieceCount;
        final validRed =
            p.side == Side.red && r >= 7 && r <= 9 && c >= 3 && c <= 5;
        final validBlack =
            p.side == Side.black && r >= 0 && r <= 2 && c >= 3 && c <= 5;
        if (!validRed && !validBlack) {
          return BoardValidationError.invalidPiecePosition;
        }
        return null;

      case PieceType.advisor:
        if (count > 2) return BoardValidationError.invalidPieceCount;
        final validSet = p.side == Side.red
            ? _redAdvisorSquares
            : _blackAdvisorSquares;
        return validSet.contains(index)
            ? null
            : BoardValidationError.invalidPiecePosition;

      case PieceType.elephant:
        if (count > 2) return BoardValidationError.invalidPieceCount;
        final validSet = p.side == Side.red
            ? _redElephantSquares
            : _blackElephantSquares;
        return validSet.contains(index)
            ? null
            : BoardValidationError.invalidPiecePosition;

      case PieceType.horse:
      case PieceType.chariot:
      case PieceType.cannon:
        return count > 2 ? BoardValidationError.invalidPieceCount : null;

      case PieceType.soldier:
        if (count > 5) return BoardValidationError.invalidPieceCount;
        if (p.side == Side.red) {
          if (r > 6 || (r >= 5 && c % 2 != 0)) {
            return BoardValidationError.invalidPiecePosition;
          }
        } else {
          if (r < 3 || (r <= 4 && c % 2 != 0)) {
            return BoardValidationError.invalidPiecePosition;
          }
        }
        return null;
    }
  }

  static bool _areGeneralsFacing(
    List<Piece?> board,
    int redGeneralPos,
    int blackGeneralPos,
  ) {
    final redCol = redGeneralPos % BoardConstants.cols;
    final blackCol = blackGeneralPos % BoardConstants.cols;
    if (redCol != blackCol) return false;

    final startRow = (blackGeneralPos ~/ BoardConstants.cols) + 1;
    final endRow = redGeneralPos ~/ BoardConstants.cols;
    for (int r = startRow; r < endRow; r++) {
      if (board[r * BoardConstants.cols + redCol] != null) {
        return false;
      }
    }
    return true;
  }
}
