import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  String _getStatusText(GameState state) {
    if (state.isAiThinking) {
      return 'Máy đang suy nghĩ...';
    }
    return switch (state.status) {
      GameStatus.redWon => 'BẠN THẮNG (CHIẾU BÍ)!',
      GameStatus.blackWon => 'MÁY THẮNG (CHIẾU BÍ)!',
      GameStatus.check =>
        'CHIẾU TƯỚNG! Lượt ${state.currentTurn == Side.red ? "Bạn (Đỏ)" : "Máy (Đen)"}',
      GameStatus.playing =>
        state.currentTurn == Side.red
            ? 'Lượt của bạn (Quân Đỏ)'
            : 'Lượt của Máy',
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
        actions: [
          BlocBuilder<GameBloc, GameState>(
            buildWhen: (prev, curr) => prev.difficulty != curr.difficulty,
            builder: (context, state) {
              return PopupMenuButton<AiDifficulty>(
                icon: const Icon(Icons.tune),
                tooltip: 'Chọn cấp độ máy',
                initialValue: state.difficulty,
                onSelected: (difficulty) {
                  context.read<GameBloc>().add(DifficultyChanged(difficulty));
                },
                itemBuilder: (context) => AiDifficulty.values
                    .map(
                      (diff) => PopupMenuItem(
                        value: diff,
                        child: Row(
                          children: [
                            Icon(
                              diff == state.difficulty
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: Colors.brown,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(diff.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<GameBloc, GameState>(
        builder: (context, state) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Thanh thông báo trạng thái & Cấp độ hiện tại
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(
                      'Cấp độ: ${state.difficulty.label}',
                      style: TextStyle(
                        color: Colors.amber.shade200,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (state.isAiThinking) ...[
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.amberAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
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
                      ],
                    ),
                  ],
                ),
              ),

              // Khu vực Bàn cờ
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
                                        if (piece != null)
                                          PieceWidget(
                                            piece: piece,
                                            isSelected: isSelected,
                                            size: pieceSize,
                                          ),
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

              // Thanh nút chức năng
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed:
                          (!state.isAiThinking && state.fenHistory.length > 1)
                          ? () => context.read<GameBloc>().add(
                              const UndoRequested(),
                            )
                          : null,
                      icon: const Icon(Icons.undo),
                      label: const Text('Đi lại'),
                    ),
                    ElevatedButton.icon(
                      onPressed: !state.isAiThinking
                          ? () => context.read<GameBloc>().add(
                              const GameStarted(),
                            )
                          : null,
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
