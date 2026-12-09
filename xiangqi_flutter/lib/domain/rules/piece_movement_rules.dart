import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

class PieceMovementRules {
  static const List<(int, int)> _orthogonalDirs = [
    (-1, 0),
    (1, 0),
    (0, -1),
    (0, 1),
  ];

  static const List<(int, int)> _diagonalDirs = [
    (-1, -1),
    (-1, 1),
    (1, -1),
    (1, 1),
  ];

  static const List<(int, int)> _elephantDirs = [
    (-2, -2),
    (-2, 2),
    (2, -2),
    (2, 2),
  ];

  static const List<(int, int, int, int)> _horseSteps = [
    (-2, -1, -1, 0),
    (-2, 1, -1, 0),
    (2, -1, 1, 0),
    (2, 1, 1, 0),
    (-1, -2, 0, -1),
    (1, -2, 0, -1),
    (-1, 2, 0, 1),
    (1, 2, 0, 1),
  ];

  /// Tính các nước đi theo quy tắc hình học của từng loại quân (chưa xét chiếu tướng).
  static List<int> getPseudoLegalMoves(
    List<Piece?> board,
    int from,
    Piece piece, {
    bool allowFullBoardAdvisorElephant = false,
  }) {
    final row = from ~/ BoardConstants.cols;
    final col = from % BoardConstants.cols;
    final moves = <int>[];

    void addIfValid(int r, int c) {
      if (!_isInsideBoard(r, c)) return;
      final targetIndex = r * BoardConstants.cols + c;
      final targetPiece = board[targetIndex];
      if (targetPiece == null || targetPiece.side != piece.side) {
        moves.add(targetIndex);
      }
    }

    switch (piece.type) {
      case PieceType.general:
        _addPalaceMoves(row, col, piece.side, _orthogonalDirs, addIfValid);
        break;

      case PieceType.advisor:
        if (allowFullBoardAdvisorElephant) {
          for (final (dr, dc) in _diagonalDirs) {
            addIfValid(row + dr, col + dc);
          }
        } else {
          _addPalaceMoves(row, col, piece.side, _diagonalDirs, addIfValid);
        }
        break;

      case PieceType.elephant:
        _addElephantMoves(
          board,
          row,
          col,
          piece.side,
          addIfValid,
          allowCrossRiver: allowFullBoardAdvisorElephant,
        );
        break;

      case PieceType.horse:
        _addHorseMoves(board, row, col, addIfValid);
        break;

      case PieceType.chariot:
        _addChariotMoves(board, row, col, piece.side, moves);
        break;

      case PieceType.cannon:
        _addCannonMoves(board, row, col, piece.side, moves);
        break;

      case PieceType.soldier:
        _addSoldierMoves(row, col, piece.side, addIfValid);
        break;
    }

    return moves;
  }

  static void _addPalaceMoves(
    int row,
    int col,
    Side side,
    List<(int, int)> dirs,
    void Function(int r, int c) addIfValid,
  ) {
    for (final (dr, dc) in dirs) {
      final nr = row + dr;
      final nc = col + dc;
      if (_isInPalace(nr, nc, side)) {
        addIfValid(nr, nc);
      }
    }
  }

  static void _addElephantMoves(
    List<Piece?> board,
    int row,
    int col,
    Side side,
    void Function(int r, int c) addIfValid, {
    bool allowCrossRiver = false,
  }) {
    for (final (dr, dc) in _elephantDirs) {
      final nr = row + dr;
      final nc = col + dc;
      if (!allowCrossRiver) {
        if (side == Side.red && nr < 5) continue;
        if (side == Side.black && nr > 4) continue;
      }

      if (_isInsideBoard(nr, nc)) {
        final eyeR = row + dr ~/ 2;
        final eyeC = col + dc ~/ 2;
        if (board[eyeR * BoardConstants.cols + eyeC] == null) {
          addIfValid(nr, nc);
        }
      }
    }
  }

  static void _addHorseMoves(
    List<Piece?> board,
    int row,
    int col,
    void Function(int r, int c) addIfValid,
  ) {
    for (final (dr, dc, legDr, legDc) in _horseSteps) {
      final nr = row + dr;
      final nc = col + dc;
      final legR = row + legDr;
      final legC = col + legDc;
      if (_isInsideBoard(nr, nc) &&
          board[legR * BoardConstants.cols + legC] == null) {
        addIfValid(nr, nc);
      }
    }
  }

  static void _addChariotMoves(
    List<Piece?> board,
    int row,
    int col,
    Side side,
    List<int> moves,
  ) {
    for (final (dr, dc) in _orthogonalDirs) {
      int nr = row + dr;
      int nc = col + dc;
      while (_isInsideBoard(nr, nc)) {
        final idx = nr * BoardConstants.cols + nc;
        if (board[idx] == null) {
          moves.add(idx);
        } else {
          if (board[idx]!.side != side) moves.add(idx);
          break;
        }
        nr += dr;
        nc += dc;
      }
    }
  }

  static void _addCannonMoves(
    List<Piece?> board,
    int row,
    int col,
    Side side,
    List<int> moves,
  ) {
    for (final (dr, dc) in _orthogonalDirs) {
      int nr = row + dr;
      int nc = col + dc;
      bool hasMount = false;
      while (_isInsideBoard(nr, nc)) {
        final idx = nr * BoardConstants.cols + nc;
        if (!hasMount) {
          if (board[idx] == null) {
            moves.add(idx);
          } else {
            hasMount = true;
          }
        } else if (board[idx] != null) {
          if (board[idx]!.side != side) moves.add(idx);
          break;
        }
        nr += dr;
        nc += dc;
      }
    }
  }

  static void _addSoldierMoves(
    int row,
    int col,
    Side side,
    void Function(int r, int c) addIfValid,
  ) {
    final forward = side == Side.red ? -1 : 1;
    addIfValid(row + forward, col);

    final crossedRiver = side == Side.red ? row <= 4 : row >= 5;
    if (crossedRiver) {
      addIfValid(row, col - 1);
      addIfValid(row, col + 1);
    }
  }

  static bool _isInsideBoard(int r, int c) {
    return r >= 0 &&
        r < BoardConstants.rows &&
        c >= 0 &&
        c < BoardConstants.cols;
  }

  static bool _isInPalace(int r, int c, Side side) {
    if (c < 3 || c > 5) return false;
    if (side == Side.red) return r >= 7 && r <= 9;
    return r >= 0 && r <= 2;
  }
}
