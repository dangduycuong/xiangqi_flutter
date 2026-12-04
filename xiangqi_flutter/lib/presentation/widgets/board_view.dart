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
    // Phe nằm ở nửa trên bàn cờ (mặc định là Đen; nếu đảo chiều bàn cờ thì là Đỏ)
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
                        if (isValidMove)
                          Container(
                            width: piece == null ? 16 : pieceSize,
                            height: piece == null ? 16 : pieceSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: piece == null
                                  ? Colors.green.withValues(alpha: 0.75)
                                  : Colors.redAccent.withValues(alpha: 0.35),
                              border: piece != null
                                  ? Border.all(
                                      color: Colors.redAccent,
                                      width: 2.5,
                                    )
                                  : null,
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
