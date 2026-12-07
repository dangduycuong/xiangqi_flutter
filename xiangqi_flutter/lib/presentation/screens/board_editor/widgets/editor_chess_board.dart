import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class EditorChessBoard extends StatelessWidget {
  final BoardGrid board;
  final ValueChanged<int> onSquareTap;

  const EditorChessBoard({
    super.key,
    required this.board,
    required this.onSquareTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFF5D3A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: WoodenColors.goldBorder, width: 2.2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: AspectRatio(
              aspectRatio: 9 / 10,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final pieceSize = (constraints.maxWidth / 9) * 0.88;
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: BoardPainter()),
                      ),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: BoardConstants.cols,
                            ),
                        itemCount: BoardConstants.totalSquares,
                        itemBuilder: (context, index) {
                          final piece = board[index];
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onSquareTap(index),
                            child: Center(
                              child: piece != null
                                  ? PieceWidget(
                                      piece: piece,
                                      isSelected: false,
                                      size: pieceSize,
                                    )
                                  : Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.brown.withValues(
                                          alpha: 0.25,
                                        ),
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
