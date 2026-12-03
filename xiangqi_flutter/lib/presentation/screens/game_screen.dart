import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/move_arrow_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  String _getStatusText(GameState state) {
    if (state.isAiThinking) {
      return 'Máy đang tính toán...';
    }
    final isPlayerWon =
        (state.status == GameStatus.redWon && state.playerSide == Side.red) ||
        (state.status == GameStatus.blackWon && state.playerSide == Side.black);
    final isAiWon =
        (state.status == GameStatus.redWon && state.playerSide == Side.black) ||
        (state.status == GameStatus.blackWon && state.playerSide == Side.red);

    if (isPlayerWon) return 'BẠN THẮNG (CHIẾU BÍ)!';
    if (isAiWon) return 'MÁY THẮNG (CHIẾU BÍ)!';

    final sideName = state.currentTurn == Side.red ? 'Quân Đỏ' : 'Quân Đen';
    if (state.status == GameStatus.check) {
      return 'CHIẾU TƯỚNG! Lượt $sideName';
    }
    return state.currentTurn == state.playerSide
        ? 'Lượt của bạn ($sideName)'
        : 'Lượt của Máy ($sideName)';
  }

  void _showNewGameDialog(BuildContext screenContext, GameState currentState) {
    Side selectedSide = currentState.playerSide;
    bool isPlayerFirst = currentState.isPlayerFirst;

    showDialog(
      context: screenContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF3E2716),
              title: Text(
                'Thiết lập ván mới',
                style: TextStyle(color: Colors.amber.shade100),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1. Bạn cầm quân màu gì?',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Quân Đỏ'),
                        selected: selectedSide == Side.red,
                        onSelected: (_) =>
                            setDialogState(() => selectedSide = Side.red),
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('Quân Đen'),
                        selected: selectedSide == Side.black,
                        onSelected: (_) =>
                            setDialogState(() => selectedSide = Side.black),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '2. Thỏa thuận ai đi trước?',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Bạn đi trước'),
                        selected: isPlayerFirst,
                        onSelected: (_) =>
                            setDialogState(() => isPlayerFirst = true),
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('Máy đi trước'),
                        selected: !isPlayerFirst,
                        onSelected: (_) =>
                            setDialogState(() => isPlayerFirst = false),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Hủy',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade700,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    screenContext.read<GameBloc>().add(
                      GameStarted(
                        playerSide: selectedSide,
                        isPlayerFirst: isPlayerFirst,
                      ),
                    );
                  },
                  child: const Text('Bắt đầu'),
                ),
              ],
            );
          },
        );
      },
    );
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
          // Nút Bật/Tắt âm thanh
          BlocBuilder<GameBloc, GameState>(
            buildWhen: (prev, curr) =>
                prev.isSoundEnabled != curr.isSoundEnabled,
            builder: (context, state) {
              return IconButton(
                icon: Icon(
                  state.isSoundEnabled ? Icons.volume_up : Icons.volume_off,
                ),
                tooltip: state.isSoundEnabled ? 'Tắt âm thanh' : 'Bật âm thanh',
                onPressed: () {
                  context.read<GameBloc>().add(const SoundToggled());
                },
              );
            },
          ),
          // Nút Đảo chiều bàn cờ
          IconButton(
            icon: const Icon(Icons.swap_vert),
            tooltip: 'Đảo chiều bàn cờ',
            onPressed: () {
              context.read<GameBloc>().add(const BoardFlipped());
            },
          ),
          // Menu chọn cấp độ AI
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
              // Thanh thông báo trạng thái & Cấp độ
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(
                      'Cấp độ: ${state.difficulty.label}  •  Bạn cầm: ${state.playerSide == Side.red ? "Quân Đỏ" : "Quân Đen"}',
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
                              // Lớp 1: Mặt bàn cờ gỗ
                              Positioned.fill(
                                child: CustomPaint(painter: BoardPainter()),
                              ),

                              // Lớp 2: Lưới 90 ô & Quân cờ
                              GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: BoardConstants.cols,
                                    ),
                                itemCount: BoardConstants.totalSquares,
                                itemBuilder: (context, gridIndex) {
                                  final boardIndex = state.isBoardFlipped
                                      ? (BoardConstants.totalSquares -
                                            1 -
                                            gridIndex)
                                      : gridIndex;

                                  final piece = state.board[boardIndex];
                                  final isSelected =
                                      state.selectedIndex == boardIndex;
                                  final isValidMove = state.validMoves.contains(
                                    boardIndex,
                                  );
                                  final isLastFrom =
                                      state.lastMove?.from == boardIndex;
                                  final isLastTo =
                                      state.lastMove?.to == boardIndex;
                                  final isHintSquare =
                                      state.hintMove?.from == boardIndex ||
                                      state.hintMove?.to == boardIndex;

                                  return GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      context.read<GameBloc>().add(
                                        SquareTapped(boardIndex),
                                      );
                                    },
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Đánh dấu ô xuất phát của nước vừa đi (chấm xanh lá nổi bật)
                                        if (isLastFrom)
                                          Container(
                                            width: pieceSize * 0.42,
                                            height: pieceSize * 0.42,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF00C853)
                                                  .withOpacity(0.35),
                                              border: Border.all(
                                                color: const Color(0xFF00C853),
                                                width: 2.0,
                                              ),
                                            ),
                                          ),
                                        // Đánh dấu nước GỢI Ý từ AI (Viền vàng nhạt)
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

                                        // Quân cờ
                                        if (piece != null)
                                          PieceWidget(
                                            piece: piece,
                                            isSelected: isSelected,
                                            size: pieceSize,
                                          ),

                                        // Viền xanh lá bao sát mép ngoài quân cờ vừa đi tới
                                        if (isLastTo)
                                          IgnorePointer(
                                            child: Container(
                                              width: pieceSize * 1.06,
                                              height: pieceSize * 1.06,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFF00C853,
                                                  ),
                                                  width: 3.0,
                                                ),
                                              ),
                                            ),
                                          ),

                                        IgnorePointer(
                                          child: Container(
                                            width: pieceSize * 1.05,
                                            height: pieceSize * 1.05,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: const Color(0xFF1565C0)
                                                    .withOpacity(0.75),
                                                width: 2.2,
                                              ),
                                            ),
                                          ),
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
                                                  ? Colors.green.withOpacity(
                                                      0.75,
                                                    )
                                                  : Colors.redAccent
                                                        .withOpacity(0.35),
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
                    ),
                  ),
                ),
              ),

              // Thanh 3 nút chức năng bên dưới
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed:
                          (!state.isAiThinking &&
                              state.fenHistory.length >=
                                  (state.isPlayerFirst ? 2 : 3))
                          ? () => context.read<GameBloc>().add(
                              const UndoRequested(),
                            )
                          : null,
                      icon: const Icon(Icons.undo),
                      label: const Text('Đi lại'),
                    ),
                    ElevatedButton.icon(
                      onPressed:
                          (!state.isAiThinking &&
                              state.currentTurn == state.playerSide &&
                              state.status != GameStatus.redWon &&
                              state.status != GameStatus.blackWon)
                          ? () => context.read<GameBloc>().add(
                              const HintRequested(),
                            )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.lightbulb),
                      label: const Text('Gợi ý'),
                    ),
                    ElevatedButton.icon(
                      onPressed: !state.isAiThinking
                          ? () => _showNewGameDialog(context, state)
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
