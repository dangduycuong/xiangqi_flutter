import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/move_arrow_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';

class BoardView extends StatelessWidget {
  final GameState state;

  const BoardView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isTwoPlayers = state.gameMode == GameMode.twoPlayers;
    final topSide = state.isBoardFlipped ? Side.red : Side.black;

    return AspectRatio(
      aspectRatio: 9 / 10,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth / 9;
          final pieceSize = cellWidth * 0.88;

          return Stack(
            children: [
              // Lớp 1: Mặt bàn cờ gỗ
              Positioned.fill(child: CustomPaint(painter: BoardPainter())),

              // Lớp 2: Lưới 90 ô & Quân cờ
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: BoardConstants.cols,
                ),
                itemCount: BoardConstants.totalSquares,
                itemBuilder: (context, gridIndex) {
                  final boardIndex = state.isBoardFlipped
                      ? (BoardConstants.totalSquares - 1 - gridIndex)
                      : gridIndex;

                  final piece = state.board[boardIndex];
                  final isSelected = state.selectedIndex == boardIndex;
                  final isValidMove = state.validMoves.contains(boardIndex);
                  final isLastFrom = state.lastMove?.from == boardIndex;
                  final isLastTo = state.lastMove?.to == boardIndex;
                  final isHintSquare =
                      state.hintMove?.from == boardIndex ||
                      state.hintMove?.to == boardIndex;

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        context.read<GameBloc>().add(SquareTapped(boardIndex)),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isLastFrom)
                          Container(
                            width: pieceSize * 0.42,
                            height: pieceSize * 0.42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF00C853)
                                  .withValues(alpha: 0.35),
                              border: Border.all(
                                color: const Color(0xFF00C853),
                                width: 2.0,
                              ),
                            ),
                          ),
                        if (isHintSquare)
                          Container(
                            width: pieceSize * 1.06,
                            height: pieceSize * 1.06,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.amber.shade600,
                                width: 2.5,
                              ),
                            ),
                          ),
                        if (piece != null)
                          PieceWidget(
                            piece: piece,
                            isSelected: isSelected,
                            size: pieceSize,
                            isUpsideDown: isTwoPlayers && piece.side == topSide,
                          ),
                        if (isLastTo)
                          IgnorePointer(
                            child: Container(
                              width: pieceSize * 1.06,
                              height: pieceSize * 1.06,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF00C853),
                                  width: 3.0,
                                ),
                              ),
                            ),
                          ),
                        // Điểm nước đi hợp lệ (ô trống -> sao xanh điện quang; có quân địch -> tâm ngắm tiêu diệt)
                        if (isValidMove)
                          IgnorePointer(
                            child: piece == null
                                ? Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF4A1F05),
                                        width: 2.5,
                                      ),
                                    ),
                                  )
                                : CustomPaint(
                                    size: Size(
                                      pieceSize * 1.12,
                                      pieceSize * 1.12,
                                    ),
                                    painter: _TargetCrosshairPainter(),
                                  ),
                          ),
                      ],
                    ),
                  );
                },
              ),

              // Lớp 3: Mũi tên chỉ hướng nước vừa đi & nước gợi ý
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: MoveArrowPainter(
                      lastMove: state.lastMove,
                      hintMove: state.hintMove,
                      isBoardFlipped: state.isBoardFlipped,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Vẽ tâm ngắm tiêu diệt màu Đỏ Chu Sa cổ phong sắc nét
class _TargetCrosshairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.45;
    final innerRadius = size.width * 0.38;

    const scopeRed = Color(0xFFD50000);

    // 1. Vòng tròn dày bên ngoài
    final outerPaint = Paint()
      ..color = scopeRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawCircle(center, outerRadius, outerPaint);

    // 2. Vòng tròn mảnh đồng tâm bên trong
    final innerPaint = Paint()
      ..color = scopeRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(center, innerRadius, innerPaint);

    // 3. 4 vạch chữ thập chính (nhô ra ngoài vòng dày và chĩa nhẹ vào trong vòng mảnh)
    final mainTickPaint = Paint()
      ..color = scopeRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.butt;

    final mainOut = outerRadius + size.width * 0.11;
    final mainIn = innerRadius - size.width * 0.05;

    for (int i = 0; i < 4; i++) {
      final angle = i * (math.pi / 2);
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      canvas.drawLine(
        Offset(center.dx + cosA * mainIn, center.dy + sinA * mainIn),
        Offset(center.dx + cosA * mainOut, center.dy + sinA * mainOut),
        mainTickPaint,
      );
    }

    // 4. 4 vạch chia góc chéo 45 độ nối giữa vòng trong và vòng ngoài
    final subTickPaint = Paint()
      ..color = scopeRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.butt;

    for (int i = 0; i < 4; i++) {
      final angle = (math.pi / 4) + i * (math.pi / 2);
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      canvas.drawLine(
        Offset(center.dx + cosA * innerRadius, center.dy + sinA * innerRadius),
        Offset(center.dx + cosA * outerRadius, center.dy + sinA * outerRadius),
        subTickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
