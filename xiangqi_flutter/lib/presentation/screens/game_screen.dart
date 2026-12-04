import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_view.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game_dialog.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  String _getStatusText(GameState state) {
    if (state.isAiThinking) return 'Máy đang tính toán...';

    if (state.isForcingAiMove) {
      final sideName = state.currentTurn == Side.red ? 'Quân Đỏ' : 'Quân Đen';
      return 'ÉP NƯỚC MÁY ($sideName)';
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
    if (state.status == GameStatus.check) return 'CHIẾU TƯỚNG! Lượt $sideName';

    return state.currentTurn == state.playerSide
        ? 'Lượt của bạn ($sideName)'
        : 'Lượt của Máy ($sideName)';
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
            buildWhen: (prev, curr) =>
                prev.isSoundEnabled != curr.isSoundEnabled,
            builder: (context, state) {
              return IconButton(
                icon: Icon(
                  state.isSoundEnabled ? Icons.volume_up : Icons.volume_off,
                ),
                tooltip: state.isSoundEnabled ? 'Tắt âm thanh' : 'Bật âm thanh',
                onPressed: () =>
                    context.read<GameBloc>().add(const SoundToggled()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.swap_vert),
            tooltip: 'Đảo chiều bàn cờ',
            onPressed: () => context.read<GameBloc>().add(const BoardFlipped()),
          ),
          BlocBuilder<GameBloc, GameState>(
            buildWhen: (prev, curr) => prev.difficulty != curr.difficulty,
            builder: (context, state) {
              return PopupMenuButton<AiDifficulty>(
                icon: const Icon(Icons.tune),
                tooltip: 'Chọn cấp độ máy',
                initialValue: state.difficulty,
                onSelected: (difficulty) =>
                    context.read<GameBloc>().add(DifficultyChanged(difficulty)),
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
          final canUndo =
              !state.isAiThinking &&
              !state.isForcingAiMove &&
              state.fenHistory.length >= (state.isPlayerFirst ? 2 : 3);
          final canHint =
              !state.isAiThinking &&
              !state.isForcingAiMove &&
              state.currentTurn == state.playerSide &&
              state.status != GameStatus.redWon &&
              state.status != GameStatus.blackWon;
          final canForce =
              !state.isAiThinking &&
              state.fenHistory.length >= 2 &&
              state.status != GameStatus.redWon &&
              state.status != GameStatus.blackWon;

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(
                      '${state.difficulty.label}  •  Bạn cầm: ${state.playerSide == Side.red ? "Quân Đỏ" : "Quân Đen"}',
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
                            color: state.isForcingAiMove
                                ? Colors.lightGreenAccent
                                : (state.status == GameStatus.check ||
                                          state.status == GameStatus.redWon ||
                                          state.status == GameStatus.blackWon
                                      ? Colors.amberAccent
                                      : Colors.white),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: BoardView(state: state),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 24,
                  top: 8,
                  left: 8,
                  right: 8,
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: canUndo
                          ? () => context.read<GameBloc>().add(
                              const UndoRequested(),
                            )
                          : null,
                      style: ElevatedButton.styleFrom(
                        disabledBackgroundColor: Colors.white12,
                        disabledForegroundColor: Colors.white38,
                      ),
                      icon: const Icon(Icons.undo, size: 18),
                      label: const Text('Đi lại'),
                    ),
                    ElevatedButton.icon(
                      onPressed: canForce
                          ? () => context.read<GameBloc>().add(
                              const ForceAiMoveToggled(),
                            )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: state.isForcingAiMove
                            ? Colors.green.shade700
                            : null,
                        foregroundColor: state.isForcingAiMove
                            ? Colors.white
                            : null,
                        disabledBackgroundColor: Colors.white12,
                        disabledForegroundColor: Colors.white38,
                      ),
                      icon: Icon(
                        state.isForcingAiMove ? Icons.close : Icons.edit,
                        size: 18,
                      ),
                      label: Text(state.isForcingAiMove ? 'Hủy ép' : 'Ép nước'),
                    ),
                    ElevatedButton.icon(
                      onPressed: canHint
                          ? () => context.read<GameBloc>().add(
                              const HintRequested(),
                            )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.white12,
                        disabledForegroundColor: Colors.white38,
                      ),
                      icon: const Icon(Icons.lightbulb, size: 18),
                      label: const Text('Gợi ý'),
                    ),
                    ElevatedButton.icon(
                      onPressed: !state.isAiThinking
                          ? () => NewGameDialog.show(context, state)
                          : null,
                      icon: const Icon(Icons.refresh, size: 18),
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
