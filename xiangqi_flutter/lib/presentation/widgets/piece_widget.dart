import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

class PieceWidget extends StatelessWidget {
  final Piece piece;
  final bool isSelected;
  final double size;
  final bool isUpsideDown;

  const PieceWidget({
    super.key,
    required this.piece,
    required this.isSelected,
    required this.size,
    this.isUpsideDown = false,
  });

  String get _chineseLabel {
    return switch ((piece.side, piece.type)) {
      (Side.red, PieceType.general) => '帥',
      (Side.black, PieceType.general) => '將',
      (Side.red, PieceType.advisor) => '仕',
      (Side.black, PieceType.advisor) => '士',
      (Side.red, PieceType.elephant) => '相',
      (Side.black, PieceType.elephant) => '象',
      (Side.red, PieceType.horse) => '傌',
      (Side.black, PieceType.horse) => '馬',
      (Side.red, PieceType.chariot) => '俥',
      (Side.black, PieceType.chariot) => '車',
      (Side.red, PieceType.cannon) => '炮',
      (Side.black, PieceType.cannon) => '砲',
      (Side.red, PieceType.soldier) => '兵',
      (Side.black, PieceType.soldier) => '卒',
    };
  }

  @override
  Widget build(BuildContext context) {
    final mainColor = piece.side == Side.red
        ? const Color(0xFFB71C1C)
        : const Color(0xFF1E1E1E);

    return AnimatedScale(
      scale: isSelected ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: Transform.rotate(
        angle: isUpsideDown ? math.pi : 0,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFDF3E1),
            border: Border.all(
              color: isSelected ? Colors.amber.shade700 : mainColor,
              width: isSelected ? 3.0 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: isSelected ? 6 : 3,
                offset: Offset(0, isSelected ? 4 : 2),
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: mainColor.withValues(alpha: 0.4),
                width: 1.0,
              ),
            ),
            child: Center(
              child: Text(
                _chineseLabel,
                style: TextStyle(
                  color: mainColor,
                  fontSize: size * 0.52,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'serif',
                  height: 1.1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
