import 'dart:math';

import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';

class PikafishFallbackHelper {
  /// Suy ra danh sách nước đi UCCI từ lịch sử FEN để Pikafish nhận diện lặp nước
  static List<String> extractUcciMoves(List<String> fenHistory) {
    final moves = <String>[];
    for (int i = 0; i < fenHistory.length - 1; i++) {
      final b1 = FenHelper.fenToBoard(fenHistory[i]);
      final b2 = FenHelper.fenToBoard(fenHistory[i + 1]);
      int? fromIdx;
      int? toIdx;

      for (int sq = 0; sq < 90; sq++) {
        if (b1[sq] != null && b2[sq] == null) {
          fromIdx = sq;
        } else if (b1[sq] != b2[sq] && b2[sq] != null) {
          toIdx = sq;
        }
      }

      if (fromIdx != null && toIdx != null) {
        moves.add(FenHelper.moveToUcci(Move(from: fromIdx, to: toIdx)));
      }
    }
    return moves;
  }

  /// Lọc danh sách các nước đi hợp lệ KHÔNG làm lặp lại hình cờ cũ
  static List<String> getNonRepeatingUcciMoves(
    String currentFen,
    List<String> fenHistory,
  ) {
    final board = FenHelper.fenToBoard(currentFen);
    final turn = FenHelper.getTurnFromFen(currentFen);
    final nextSide = turn == Side.red ? Side.black : Side.red;

    final seenBoards = fenHistory.map((f) => f.split(' ')[0]).toSet();
    final safeMoves = <String>[];

    for (int from = 0; from < 90; from++) {
      final p = board[from];
      if (p != null && p.side == turn) {
        final targets = MoveValidator.getValidMoves(board, from);
        for (final to in targets) {
          final nextBoard = [...board];
          nextBoard[to] = nextBoard[from];
          nextBoard[from] = null;

          final nextBoardPart = FenHelper.boardToFen(
            nextBoard,
            nextSide,
          ).split(' ')[0];
          if (!seenBoards.contains(nextBoardPart)) {
            safeMoves.add(FenHelper.moveToUcci(Move(from: from, to: to)));
          }
        }
      }
    }
    return safeMoves;
  }

  /// Nước đi dự phòng hợp lệ nếu Pikafish gặp lỗi hoặc quá thời gian
  static Move? getFallbackMove(String fen, List<String> fenHistory) {
    final safeMoves = getNonRepeatingUcciMoves(fen, fenHistory);
    if (safeMoves.isNotEmpty) {
      final pick = safeMoves[Random().nextInt(safeMoves.length)];
      return FenHelper.ucciToMove(pick);
    }

    final board = FenHelper.fenToBoard(fen);
    final turn = FenHelper.getTurnFromFen(fen);
    final allMoves = <Move>[];
    for (int from = 0; from < 90; from++) {
      final p = board[from];
      if (p != null && p.side == turn) {
        for (final to in MoveValidator.getValidMoves(board, from)) {
          allMoves.add(Move(from: from, to: to));
        }
      }
    }
    if (allMoves.isEmpty) return null;
    return allMoves[Random().nextInt(allMoves.length)];
  }
}
