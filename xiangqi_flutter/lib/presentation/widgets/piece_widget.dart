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
    if (piece.isFaceDown) return '❖';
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
    final isRed = piece.side == Side.red;
    final mainColor = isRed ? const Color(0xFFC62828) : const Color(0xFF1A2327);
    const indicatorBrown = Color(0xFF4A1F05);
    final scaleFactor = isSelected ? 1.15 : 1.0;

    final gradientColors = piece.isFaceDown
        ? (isRed
              ? const [Color(0xFF8E2424), Color(0xFF5D1313), Color(0xFF3A0909)]
              : const [Color(0xFF37474F), Color(0xFF212B30), Color(0xFF11171A)])
        : const [Color(0xFFFFFBF0), Color(0xFFF3DFBA), Color(0xFFD7B57E)];

    final textColor = piece.isFaceDown ? const Color(0xFFE6C280) : mainColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      transform: Matrix4.identity()
        ..translateByDouble(0.0, isSelected ? -6.0 : 0.0, 0.0, 1.0)
        ..scaleByDouble(scaleFactor, scaleFactor, 1.0, 1.0),
      transformAlignment: Alignment.center,
      child: Transform.rotate(
        angle: isUpsideDown ? math.pi : 0,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.35),
              radius: 0.85,
              colors: gradientColors,
              stops: const [0.0, 0.65, 1.0],
            ),
            border: Border.all(
              color: isSelected
                  ? indicatorBrown
                  : (piece.isFaceDown
                        ? const Color(0xFFD4A359)
                        : const Color(0xFF8D6E63)),
              width: isSelected ? 2.8 : 1.8,
            ),
            boxShadow: [
              const BoxShadow(
                color: Color(0xFF3E2723),
                offset: Offset(0, 3),
                blurRadius: 1,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.55 : 0.45),
                offset: Offset(0, isSelected ? 12 : 3),
                blurRadius: isSelected ? 12 : 5,
                spreadRadius: isSelected ? -1 : 0,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? indicatorBrown
                    : textColor.withValues(alpha: 0.65),
                width: isSelected ? 1.8 : 1.4,
              ),
            ),
            child: Center(
              child: Text(
                _chineseLabel,
                style: TextStyle(
                  color: textColor,
                  fontSize: size * (piece.isFaceDown ? 0.46 : 0.52),
                  fontWeight: FontWeight.w900,
                  fontFamily: 'serif',
                  height: 1.08,
                  shadows: piece.isFaceDown
                      ? null
                      : const [
                          Shadow(
                            color: Colors.white70,
                            offset: Offset(0, 1),
                            blurRadius: 0.5,
                          ),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
