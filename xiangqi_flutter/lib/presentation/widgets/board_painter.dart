import 'package:material_ui/material_ui.dart';

class BoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / 9;
    final cellHeight = size.height / 10;

    // 1. Nền gỗ hoàng dương ấm áp
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE6C288), Color(0xFFD5A96A), Color(0xFFC89855)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Tọa độ tâm của 4 góc bàn cờ (cách mép nửa ô)
    final leftX = cellWidth * 0.5;
    final rightX = cellWidth * 8.5;
    final topY = cellHeight * 0.5;
    final bottomY = cellHeight * 9.5;

    final linePaint = Paint()
      ..color = const Color(0xFF4E2A0C)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final outerFramePaint = Paint()
      ..color = const Color(0xFF4E2A0C)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;

    // 2. Viền khung kép cổ điển bao quanh bàn cờ
    const frameGap = 4.5;
    canvas.drawRect(
      Rect.fromLTRB(
        leftX - frameGap,
        topY - frameGap,
        rightX + frameGap,
        bottomY + frameGap,
      ),
      outerFramePaint,
    );

    // 3. Vẽ 10 đường ngang
    for (int row = 0; row < 10; row++) {
      final y = (row + 0.5) * cellHeight;
      canvas.drawLine(Offset(leftX, y), Offset(rightX, y), linePaint);
    }

    // 4. Vẽ 9 đường dọc (2 đường biên xuyên suốt, 7 đường giữa ngắt qua sông)
    final riverTopY = 4.5 * cellHeight;
    final riverBottomY = 5.5 * cellHeight;
    for (int col = 0; col < 9; col++) {
      final x = (col + 0.5) * cellWidth;
      if (col == 0 || col == 8) {
        canvas.drawLine(Offset(x, topY), Offset(x, bottomY), linePaint);
      } else {
        canvas.drawLine(Offset(x, topY), Offset(x, riverTopY), linePaint);
        canvas.drawLine(Offset(x, riverBottomY), Offset(x, bottomY), linePaint);
      }
    }

    // 5. Vẽ 4 đường chéo Cung Tướng (trên và dưới)
    canvas.drawLine(
      Offset(3.5 * cellWidth, 0.5 * cellHeight),
      Offset(5.5 * cellWidth, 2.5 * cellHeight),
      linePaint,
    );
    canvas.drawLine(
      Offset(5.5 * cellWidth, 0.5 * cellHeight),
      Offset(3.5 * cellWidth, 2.5 * cellHeight),
      linePaint,
    );
    canvas.drawLine(
      Offset(3.5 * cellWidth, 7.5 * cellHeight),
      Offset(5.5 * cellWidth, 9.5 * cellHeight),
      linePaint,
    );
    canvas.drawLine(
      Offset(5.5 * cellWidth, 7.5 * cellHeight),
      Offset(3.5 * cellWidth, 9.5 * cellHeight),
      linePaint,
    );

    // 6. Vẽ 14 ký hiệu chữ thập hoa thị tại vị trí Pháo và Tốt
    final markPaint = Paint()
      ..color = const Color(0xFF4E2A0C).withValues(alpha: 0.85)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    // 4 vị trí Pháo
    const cannonCoords = [(2, 1), (2, 7), (7, 1), (7, 7)];
    for (final (r, c) in cannonCoords) {
      _drawCrossMark(canvas, r, c, cellWidth, cellHeight, markPaint);
    }

    // 10 vị trí Tốt (hàng 3 và hàng 6, các cột 0, 2, 4, 6, 8)
    const pawnCoords = [
      (3, 0),
      (3, 2),
      (3, 4),
      (3, 6),
      (3, 8),
      (6, 0),
      (6, 2),
      (6, 4),
      (6, 6),
      (6, 8),
    ];
    for (final (r, c) in pawnCoords) {
      _drawCrossMark(canvas, r, c, cellWidth, cellHeight, markPaint);
    }

    // 7. Vẽ chữ "楚河" và "漢界" ở giữa sông
    final riverCenterY = 5.0 * cellHeight;
    _drawRiverText(canvas, '楚 河', 2.4 * cellWidth, riverCenterY, cellHeight);
    _drawRiverText(canvas, '漢 界', 6.6 * cellWidth, riverCenterY, cellHeight);
  }

  /// Vẽ 4 góc chữ thập nhỏ quanh giao điểm (ở cột 0 chỉ vẽ nửa phải, cột 8 chỉ vẽ nửa trái)
  void _drawCrossMark(
    Canvas canvas,
    int row,
    int col,
    double cellWidth,
    double cellHeight,
    Paint paint,
  ) {
    final cx = (col + 0.5) * cellWidth;
    final cy = (row + 0.5) * cellHeight;
    final gap = cellWidth * 0.09;
    final len = cellWidth * 0.16;

    // Nửa bên trái giao điểm (chỉ vẽ khi col > 0)
    if (col > 0) {
      canvas.drawLine(
        Offset(cx - gap - len, cy - gap),
        Offset(cx - gap, cy - gap),
        paint,
      );
      canvas.drawLine(
        Offset(cx - gap, cy - gap - len),
        Offset(cx - gap, cy - gap),
        paint,
      );
      canvas.drawLine(
        Offset(cx - gap - len, cy + gap),
        Offset(cx - gap, cy + gap),
        paint,
      );
      canvas.drawLine(
        Offset(cx - gap, cy + gap + len),
        Offset(cx - gap, cy + gap),
        paint,
      );
    }

    // Nửa bên phải giao điểm (chỉ vẽ khi col < 8)
    if (col < 8) {
      canvas.drawLine(
        Offset(cx + gap, cy - gap),
        Offset(cx + gap + len, cy - gap),
        paint,
      );
      canvas.drawLine(
        Offset(cx + gap, cy - gap - len),
        Offset(cx + gap, cy - gap),
        paint,
      );
      canvas.drawLine(
        Offset(cx + gap, cy + gap),
        Offset(cx + gap + len, cy + gap),
        paint,
      );
      canvas.drawLine(
        Offset(cx + gap, cy + gap + len),
        Offset(cx + gap, cy + gap),
        paint,
      );
    }
  }

  void _drawRiverText(
    Canvas canvas,
    String text,
    double centerX,
    double centerY,
    double cellHeight,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFF4E2A0C).withValues(alpha: 0.8),
          fontSize: cellHeight * 0.46,
          fontWeight: FontWeight.w800,
          fontFamily: 'serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(centerX - textPainter.width / 2, centerY - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
