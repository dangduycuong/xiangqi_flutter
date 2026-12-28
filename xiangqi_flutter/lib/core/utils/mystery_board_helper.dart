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
}
