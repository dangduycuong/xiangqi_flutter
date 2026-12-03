import 'package:material_ui/material_ui.dart';

class BoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / 9;
    final cellHeight = size.height / 10;

    // 1. Nền gỗ bàn cờ
    final bgPaint = Paint()..color = const Color(0xFFE8C186);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Bút vẽ đường kẻ
    final linePaint = Paint()
      ..color = const Color(0xFF4A2E11)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final borderPaint = Paint()
      ..color = const Color(0xFF4A2E11)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // Tâm các giao điểm ở 4 góc bàn cờ
    final left = cellWidth / 2;
    final right = size.width - cellWidth / 2;
    final top = cellHeight / 2;
    final bottom = size.height - cellHeight / 2;

    // 2. Viền ngoài cùng
    canvas.drawRect(
      Rect.fromLTRB(left - 4, top - 4, right + 4, bottom + 4),
      borderPaint,
    );
    canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), linePaint);

    // 3. Vẽ 10 đường ngang
    for (int r = 1; r < 9; r++) {
      final y = top + r * cellHeight;
      canvas.drawLine(Offset(left, y), Offset(right, y), linePaint);
    }

    // 4. Vẽ 9 đường dọc (ngắt quãng ở sông trừ 2 biên)
    final riverTop = top + 4 * cellHeight;
    final riverBottom = top + 5 * cellHeight;
    for (int c = 1; c < 8; c++) {
      final x = left + c * cellWidth;
      canvas.drawLine(Offset(x, top), Offset(x, riverTop), linePaint);
      canvas.drawLine(Offset(x, riverBottom), Offset(x, bottom), linePaint);
    }

    // 5. Vẽ 4 đường chéo Cửu Cung (Tướng & Sĩ)
    // Cung Đen (trên)
    canvas.drawLine(
      Offset(left + 3 * cellWidth, top),
      Offset(left + 5 * cellWidth, top + 2 * cellHeight),
      linePaint,
    );
    canvas.drawLine(
      Offset(left + 5 * cellWidth, top),
      Offset(left + 3 * cellWidth, top + 2 * cellHeight),
      linePaint,
    );
    // Cung Đỏ (dưới)
    canvas.drawLine(
      Offset(left + 3 * cellWidth, bottom - 2 * cellHeight),
      Offset(left + 5 * cellWidth, bottom),
      linePaint,
    );
    canvas.drawLine(
      Offset(left + 5 * cellWidth, bottom - 2 * cellHeight),
      Offset(left + 3 * cellWidth, bottom),
      linePaint,
    );

    // 6. Vẽ chữ Sở Hà - Hán Giới giữa sông
    _drawRiverText(
      canvas,
      '楚 河',
      left + 2 * cellWidth,
      (riverTop + riverBottom) / 2,
      cellHeight,
    );
    _drawRiverText(
      canvas,
      '漢 界',
      left + 6 * cellWidth,
      (riverTop + riverBottom) / 2,
      cellHeight,
    );
  }

  void _drawRiverText(
    Canvas canvas,
    String text,
    double x,
    double y,
    double cellHeight,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFF4A2E11).withValues(alpha: 0.75),
          fontSize: cellHeight * 0.45,
          fontWeight: FontWeight.bold,
          fontFamily: 'serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
