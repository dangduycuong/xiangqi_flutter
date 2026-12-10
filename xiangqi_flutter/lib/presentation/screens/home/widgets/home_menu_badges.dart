import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

/// Huy hiệu AI phong cách cổ phong (Sơn mài trầm & Sao vàng kim)
class GeminiAiBadge extends StatelessWidget {
  const GeminiAiBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.2, -0.2),
          colors: [Color(0xFF4A2511), Color(0xFF231006)],
        ),
        border: Border.all(color: WoodenColors.goldBorder, width: 2.4),
        boxShadow: const [
          BoxShadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 3),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: WoodenColors.goldBorder.withValues(alpha: 0.45),
            width: 1.0,
          ),
        ),
        child: Center(
          child: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF59D), Color(0xFFFFCA28), Color(0xFFFF8F00)],
            ).createShader(bounds),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

/// Huy hiệu quân Tướng cổ phong đồng bộ chất liệu gỗ trầm & vàng kim
class AncientGeneralBadge extends StatelessWidget {
  const AncientGeneralBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.25, -0.25),
          colors: [Color(0xFF8D5524), Color(0xFF4E2A0E), Color(0xFF2C1505)],
        ),
        border: Border.all(color: WoodenColors.goldBorder, width: 2.4),
        boxShadow: const [
          BoxShadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 3),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: WoodenColors.goldBorder.withValues(alpha: 0.65),
            width: 1.3,
          ),
        ),
        child: Center(
          child: Text(
            '帥',
            style: TextStyle(
              color: WoodenColors.goldBorder.withValues(alpha: 0.95),
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontFamily: 'serif',
              shadows: const [
                Shadow(
                  color: Colors.black87,
                  offset: Offset(0, 1.5),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Huy hiệu quân cờ đang úp nắp gỗ trong Cờ Úp
class FaceDownPieceBadge extends StatelessWidget {
  const FaceDownPieceBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.25, -0.25),
          colors: [Color(0xFF8D5524), Color(0xFF4E2A0E), Color(0xFF2C1505)],
        ),
        border: Border.all(color: WoodenColors.goldBorder, width: 2.4),
        boxShadow: const [
          BoxShadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 3),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: WoodenColors.goldBorder.withValues(alpha: 0.65),
            width: 1.3,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.question_mark_rounded,
            size: 18,
            color: WoodenColors.goldBorder.withValues(alpha: 0.85),
          ),
        ),
      ),
    );
  }
}

/// Huy hiệu bàn cờ mini với 3 quân cờ thế đặt sẵn
class MiniPuzzleBoardBadge extends StatelessWidget {
  const MiniPuzzleBoardBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFF3D59B), Color(0xFFC89B54)],
        ),
        border: Border.all(color: const Color(0xFF5D2E0C), width: 2.4),
        boxShadow: const [
          BoxShadow(color: Colors.black38, offset: Offset(0, 2), blurRadius: 3),
        ],
      ),
      child: ClipOval(child: CustomPaint(painter: _MiniBoardPainter())),
    );
  }
}

class _MiniBoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF5D2E0C).withValues(alpha: 0.65)
      ..strokeWidth = 1.1;

    for (int i = 1; i <= 3; i++) {
      final pos = size.width * (i / 4);
      canvas.drawLine(Offset(pos, 4), Offset(pos, size.height - 4), linePaint);
      canvas.drawLine(Offset(4, pos), Offset(size.width - 4, pos), linePaint);
    }

    void drawMiniPiece(Offset center, Color fillColor) {
      canvas.drawCircle(
        center + const Offset(0, 1),
        5.2,
        Paint()..color = Colors.black38,
      );
      canvas.drawCircle(center, 5.0, Paint()..color = const Color(0xFFFFF8E7));
      canvas.drawCircle(
        center,
        5.0,
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.drawCircle(center, 2.2, Paint()..color = fillColor);
    }

    drawMiniPiece(
      Offset(size.width * 0.32, size.height * 0.34),
      const Color(0xFF1E1E1E),
    );
    drawMiniPiece(
      Offset(size.width * 0.66, size.height * 0.42),
      const Color(0xFFB71C1C),
    );
    drawMiniPiece(
      Offset(size.width * 0.46, size.height * 0.68),
      const Color(0xFFB71C1C),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
