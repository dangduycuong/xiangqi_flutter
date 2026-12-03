import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  String _getStatusText(GameState state) {
    return switch (state.status) {
      GameStatus.redWon => 'ĐỎ THẮNG (CHIẾU BÍ)!',
      GameStatus.blackWon => 'ĐEN THẮNG (CHIẾU BÍ)!',
      GameStatus.check =>
        'CHIẾU TƯỚNG! Lượt ${state.currentTurn == Side.red ? "Đỏ" : "Đen"}',
      GameStatus.playing =>
        'Lượt đi: ${state.currentTurn == Side.red ? "Quân Đỏ" : "Quân Đen"}',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1E12),
      appBar: AppBar(
        title: const Text('Cờ Tướng Offline'),
        backgroundColor: const Color(0xFF3E2716),
        foregroundColor: Colors.amber.shade100,
        centerTitle: true,
      ),
      body: BlocBuilder<GameBloc, GameState>(
        builder: (context, state) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Thanh thông báo trạng thái ván cờ
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _getStatusText(state),
                  style: TextStyle(
                    color:
                        state.status == GameStatus.check ||
                            state.status == GameStatus.redWon ||
                            state.status == GameStatus.blackWon
                        ? Colors.amberAccent
                        : Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Khu vực Bàn cờ tỷ lệ chuẩn 9:10
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: AspectRatio(
                      aspectRatio: 9 / 10,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cellWidth = constraints.maxWidth / 9;
                          final pieceSize = cellWidth * 0.88;

                          return Stack(
                            children: [
                              // Lớp 1: Mặt bàn cờ gỗ
                              Positioned.fill(
                                child: CustomPaint(painter: BoardPainter()),
                              ),

                              // Lớp 2: Lưới 90 ô tương tác & Quân cờ
                              GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: BoardConstants.cols,
                                    ),
                                itemCount: BoardConstants.totalSquares,
                                itemBuilder: (context, index) {
                                  final piece = state.board[index];
                                  final isSelected =
                                      state.selectedIndex == index;
                                  final isValidMove = state.validMoves.contains(
                                    index,
                                  );
                                  final isLastMove =
                                      state.lastMove?.from == index ||
                                      state.lastMove?.to == index;

                                  return GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      context.read<GameBloc>().add(
                                        SquareTapped(index),
                                      );
                                    },
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Đánh dấu nước vừa đi
                                        if (isLastMove)
                                          Container(
                                            width: pieceSize * 0.95,
                                            height: pieceSize * 0.95,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.blueAccent
                                                    .withValues(alpha: 0.7),
                                                width: 2,
                                              ),
                                            ),
                                          ),

                                        // Quân cờ
                                        if (piece != null)
                                          PieceWidget(
                                            piece: piece,
                                            isSelected: isSelected,
                                            size: pieceSize,
                                          ),

                                        // Chấm xanh gợi ý nước đi hợp lệ
                                        if (isValidMove)
                                          Container(
                                            width: piece == null
                                                ? 16
                                                : pieceSize,
                                            height: piece == null
                                                ? 16
                                                : pieceSize,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: piece == null
                                                  ? Colors.green.withValues(
                                                      alpha: 0.75,
                                                    )
                                                  : Colors.redAccent.withValues(
                                                      alpha: 0.35,
                                                    ),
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
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Thanh nút chức năng bên dưới
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: state.fenHistory.length > 1
                          ? () => context.read<GameBloc>().add(
                              const UndoRequested(),
                            )
                          : null,
                      icon: const Icon(Icons.undo),
                      label: const Text('Đi lại'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          context.read<GameBloc>().add(const GameStarted()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Ván mới'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
