import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';

class MoveArrowPainter extends CustomPainter {
  final Move? lastMove;
  final Move? hintMove;
  final bool isBoardFlipped;

  MoveArrowPainter({this.lastMove, this.hintMove, this.isBoardFlipped = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (lastMove != null) {
      _drawArrow(
        canvas,
        size,
        lastMove!,
        const Color(0xFF00E5FF)
            .withValues(alpha: 0.85), // Xanh cyan sáng cho nước vừa đi
      );
    }

    if (hintMove != null) {
      _drawArrow(
        canvas,
        size,
        hintMove!,
        Colors.amberAccent.withValues(alpha: 0.9), // Vàng rực cho nước gợi ý
      );
    }
  }

  void _drawArrow(Canvas canvas, Size size, Move move, Color color) {
    final cellWidth = size.width / BoardConstants.cols;
    final cellHeight = size.height / BoardConstants.rows;

    final fromGrid = isBoardFlipped
        ? (BoardConstants.totalSquares - 1 - move.from)
        : move.from;
    final toGrid = isBoardFlipped
        ? (BoardConstants.totalSquares - 1 - move.to)
        : move.to;

    final start = Offset(
      (fromGrid % BoardConstants.cols + 0.5) * cellWidth,
      (fromGrid ~/ BoardConstants.cols + 0.5) * cellHeight,
    );
    final end = Offset(
      (toGrid % BoardConstants.cols + 0.5) * cellWidth,
      (toGrid ~/ BoardConstants.cols + 0.5) * cellHeight,
    );

    final angle = atan2(end.dy - start.dy, end.dx - start.dx);
    // Rút ngắn điểm đầu/cuối một chút để mũi tên nằm gọn đẹp trong tâm quân cờ
    final adjustedStart = Offset(
      start.dx + cos(angle) * (cellWidth * 0.2),
      start.dy + sin(angle) * (cellHeight * 0.2),
    );
    final adjustedEnd = Offset(
      end.dx - cos(angle) * (cellWidth * 0.35),
      end.dy - sin(angle) * (cellHeight * 0.35),
    );

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 1. Vẽ thân mũi tên
    canvas.drawLine(adjustedStart, adjustedEnd, linePaint);

    // 2. Vẽ đầu mũi tên tam giác
    const arrowHeadSize = 14.0;
    const arrowAngle = pi / 6;

    final path = Path()
      ..moveTo(adjustedEnd.dx, adjustedEnd.dy)
      ..lineTo(
        adjustedEnd.dx - arrowHeadSize * cos(angle - arrowAngle),
        adjustedEnd.dy - arrowHeadSize * sin(angle - arrowAngle),
      )
      ..lineTo(
        adjustedEnd.dx - arrowHeadSize * cos(angle + arrowAngle),
        adjustedEnd.dy - arrowHeadSize * sin(angle + arrowAngle),
      )
      ..close();

    final headPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, headPaint);

    // 3. Chấm tròn sáng tại điểm xuất phát
    canvas.drawCircle(start, 6.0, headPaint);
  }

  @override
  bool shouldRepaint(covariant MoveArrowPainter oldDelegate) {
    return oldDelegate.lastMove != lastMove ||
        oldDelegate.hintMove != hintMove ||
        oldDelegate.isBoardFlipped != isBoardFlipped;
  }
}
