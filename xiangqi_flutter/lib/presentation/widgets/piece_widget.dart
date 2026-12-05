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
    final isRed = piece.side == Side.red;
    final mainColor = isRed ? const Color(0xFFC62828) : const Color(0xFF1A2327);

    return AnimatedScale(
      scale: isSelected ? 1.16 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      child: Transform.rotate(
        angle: isUpsideDown ? math.pi : 0,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Hiệu ứng bề mặt quân cờ ngà voi / gỗ hoàng dương nổi khối 3D
            gradient: const RadialGradient(
              center: Alignment(-0.3, -0.35),
              radius: 0.85,
              colors: [Color(0xFFFFFBF0), Color(0xFFF3DFBA), Color(0xFFD7B57E)],
              stops: [0.0, 0.65, 1.0],
            ),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFFD54F)
                  : const Color(0xFF8D6E63),
              width: isSelected ? 3.0 : 1.8,
            ),
            boxShadow: [
              // Đế quân cờ tạo độ dày 3D
              const BoxShadow(
                color: Color(0xFF3E2723),
                offset: Offset(0, 3),
                blurRadius: 1,
              ),
              BoxShadow(
                color: isSelected
                    ? const Color(0xFFFFCA28).withValues(alpha: 0.75)
                    : Colors.black.withValues(alpha: 0.45),
                blurRadius: isSelected ? 12 : 5,
                spreadRadius: isSelected ? 2 : 0,
                offset: Offset(0, isSelected ? 5 : 3),
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: mainColor.withValues(alpha: 0.65),
                width: 1.4,
              ),
            ),
            child: Center(
              child: Text(
                _chineseLabel,
                style: TextStyle(
                  color: mainColor,
                  fontSize: size * 0.52,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'serif',
                  height: 1.08,
                  shadows: const [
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
