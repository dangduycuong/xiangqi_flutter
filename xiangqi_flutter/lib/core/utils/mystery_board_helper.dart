import 'dart:math';

import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

class MysteryBoardHelper {
  /// Tạo bàn cờ úp chuẩn với 15 quân mỗi bên được úp và xáo trộn ngẫu nhiên
  static List<Piece?> createShuffledMysteryBoard({Random? random}) {
    final rng = random ?? Random();
    final standardBoard = FenHelper.fenToBoard(
      BoardConstants.initialFenRedFirst,
    );

    final redPool = <PieceType>[];
    final blackPool = <PieceType>[];

    for (final p in standardBoard) {
      if (p != null && p.type != PieceType.general) {
        if (p.side == Side.red) {
          redPool.add(p.type);
        } else {
          blackPool.add(p.type);
        }
      }
    }

    redPool.shuffle(rng);
    blackPool.shuffle(rng);

    int redIdx = 0;
    int blackIdx = 0;
    final mysteryBoard = List<Piece?>.filled(BoardConstants.totalSquares, null);

    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final basePiece = standardBoard[i];
      if (basePiece == null) continue;

      if (basePiece.type == PieceType.general) {
        mysteryBoard[i] = basePiece;
      } else if (basePiece.side == Side.red) {
        mysteryBoard[i] = Piece(
          side: Side.red,
          type: redPool[redIdx++],
          isFaceDown: true,
          disguiseType: basePiece.type,
        );
      } else {
        mysteryBoard[i] = Piece(
          side: Side.black,
          type: blackPool[blackIdx++],
          isFaceDown: true,
          disguiseType: basePiece.type,
        );
      }
    }

    return mysteryBoard;
  }

  static const List<PieceType> customizableTypes = [
    PieceType.chariot,
    PieceType.cannon,
    PieceType.horse,
    PieceType.elephant,
    PieceType.advisor,
    PieceType.soldier,
  ];

  static int maxCountForType(PieceType type) => switch (type) {
    PieceType.general => 1,
    PieceType.soldier => 5,
    _ => 2,
  };

  /// Đếm số lượng quân đã thực sự lộ diện (chỉ tính quân đã ngửa trên bàn hoặc bị ăn khi đã ngửa).
  /// Quân bị ăn khi đang úp (isFaceDown == true) không được coi là đã biết.
  static int countKnownRevealedPieces({
    required List<Piece?> board,
    required List<Piece> capturedPieces,
    required Side side,
    required PieceType type,
    int? ignoreBoardIndex,
  }) {
    int count = 0;
    for (int i = 0; i < board.length; i++) {
      if (i == ignoreBoardIndex) continue;
      final p = board[i];
      if (p != null && p.side == side && !p.isFaceDown && p.type == type) {
        count++;
      }
    }
    for (final p in capturedPieces) {
      if (p.side == side && !p.isFaceDown && p.type == type) {
        count++;
      }
    }
    return count;
  }

  static bool canSwapToType({
    required List<Piece?> board,
    required List<Piece> capturedPieces,
    required Side side,
    required PieceType targetType,
    required int currentPieceIndex,
  }) {
    final known = countKnownRevealedPieces(
      board: board,
      capturedPieces: capturedPieces,
      side: side,
      type: targetType,
      ignoreBoardIndex: currentPieceIndex,
    );
    return known < maxCountForType(targetType);
  }
}
