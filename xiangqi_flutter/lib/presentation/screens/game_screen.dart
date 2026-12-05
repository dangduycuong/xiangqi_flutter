import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_view.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/puzzle_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  String _formatClock(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  XiangqiPuzzle? _getNextPuzzle(XiangqiPuzzle current) {
    final list = PuzzleConstants.puzzles;
    final idx = list.indexWhere((p) => p.id == current.id);
    if (idx != -1 && idx + 1 < list.length) {
      return list[idx + 1];
    }
    return null;
  }

  String _getStatusBannerText(GameState state, AppStrings s) {
    if (state.isAiThinking) return s.aiThinking;
    final sideName = state.currentTurn == Side.red ? s.redSide : s.blackSide;
    if (state.isForcingAiMove) return s.forcingAiMove(sideName);

    if (state.activePuzzle != null) {
      if (state.status == GameStatus.redWon) return s.puzzleSolved;
      if (state.status == GameStatus.blackWon) return s.aiWon;
      if (state.status == GameStatus.check)
        return '${s.checkAlert} ($sideName)';
      return state.activePuzzle!.title(state.language);
    }

    if (state.status == GameStatus.redWon) return '${s.redSide} - ${s.youWon}';
    if (state.status == GameStatus.blackWon) {
      return '${s.blackSide} - ${s.youWon}';
    }
    if (state.status == GameStatus.check) return '${s.checkAlert} ($sideName)';

    return state.gameMode == GameMode.twoPlayers
        ? s.twoPlayersMode
        : s.difficultyLabel(state.difficulty.skillLevel);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        final s = AppStrings(state.language);
        final isTwoPlayers = state.gameMode == GameMode.twoPlayers;
        final isPuzzleMode = state.activePuzzle != null;
        final isSystemPuzzle = isPuzzleMode && !state.activePuzzle!.isCustom;
        final isPuzzleSolved =
            isPuzzleMode && state.status == GameStatus.redWon;
        final nextPuzzle = isPuzzleSolved
            ? _getNextPuzzle(state.activePuzzle!)
            : null;

        final isAlertBanner =
            state.status == GameStatus.check ||
            state.status == GameStatus.redWon ||
            state.status == GameStatus.blackWon ||
            state.isForcingAiMove;

        final canUndo =
            !state.isAiThinking &&
            !state.isForcingAiMove &&
            (isTwoPlayers
                ? state.fenHistory.length >= 2
                : state.fenHistory.length >= (state.isPlayerFirst ? 2 : 3));
        final canHint =
            !state.isAiThinking &&
            !state.isForcingAiMove &&
            state.currentTurn == state.playerSide &&
            state.status != GameStatus.redWon &&
            state.status != GameStatus.blackWon;
        final canForce =
            !state.isAiThinking &&
            !isSystemPuzzle &&
            state.fenHistory.length >= 2 &&
            state.status != GameStatus.redWon &&
            state.status != GameStatus.blackWon;

        final hasClock =
            state.timeLimit != TimeLimit.unlimited && !isPuzzleMode;

        // Xác định thẻ người chơi phía trên và phía dưới theo chiều bàn cờ
        final topIsRed = state.isBoardFlipped;
        final topCard = PlayerBannerCard(
          name: topIsRed ? s.redSide : s.blackSide,
          subtitle: isTwoPlayers
              ? (topIsRed ? s.redSide : s.blackSide)
              : (state.playerSide == (topIsRed ? Side.red : Side.black)
                    ? 'YOU'
                    : 'AI'),
          generalChar: topIsRed ? '帥' : '將',
          generalColor: topIsRed
              ? const Color(0xFFB71C1C)
              : const Color(0xFF1E1E1E),
          isTurn: state.currentTurn == (topIsRed ? Side.red : Side.black),
          clockText: hasClock
              ? _formatClock(
                  topIsRed ? state.redSecondsLeft : state.blackSecondsLeft,
                )
              : null,
          isAvatarOnLeft: false,
        );

        final bottomIsRed = !state.isBoardFlipped;
        final bottomCard = PlayerBannerCard(
          name: bottomIsRed ? s.redSide : s.blackSide,
          subtitle: isTwoPlayers
              ? (bottomIsRed ? s.redSide : s.blackSide)
              : (state.playerSide == (bottomIsRed ? Side.red : Side.black)
                    ? 'YOU'
                    : 'AI'),
          generalChar: bottomIsRed ? '帥' : '將',
          generalColor: bottomIsRed
              ? const Color(0xFFB71C1C)
              : const Color(0xFF1E1E1E),
          isTurn: state.currentTurn == (bottomIsRed ? Side.red : Side.black),
          clockText: hasClock
              ? _formatClock(
                  bottomIsRed ? state.redSecondsLeft : state.blackSecondsLeft,
                )
              : null,
          isAvatarOnLeft: true,
        );

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [WoodenColors.bgLight, WoodenColors.bgDark],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Hàng trên cùng: Thẻ Kỳ Thủ phía trên + Nút Đảo bàn cờ + Chọn cấp độ
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 155, child: topCard),
                        const Spacer(),
                        WoodenCircleButton(
                          icon: Icons.swap_vert_rounded,
                          size: 42,
                          onPressed: () => context.read<GameBloc>().add(
                            const BoardFlipped(),
                          ),
                        ),
                        if (!isTwoPlayers && !isSystemPuzzle) ...[
                          const SizedBox(width: 8),
                          PopupMenuButton<AiDifficulty>(
                            color: const Color(0xFF3E2716),
                            initialValue: state.difficulty,
                            onSelected: (diff) => context.read<GameBloc>().add(
                              DifficultyChanged(diff),
                            ),
                            itemBuilder: (_) => AiDifficulty.values
                                .map(
                                  (diff) => PopupMenuItem(
                                    value: diff,
                                    child: Row(
                                      children: [
                                        Icon(
                                          diff == state.difficulty
                                              ? Icons.star_rounded
                                              : Icons.star_border_rounded,
                                          color: Colors.amberAccent,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          s.difficultyLabel(diff.skillLevel),
                                          style: TextStyle(
                                            color: diff == state.difficulty
                                                ? Colors.amberAccent
                                                : Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            child: const IgnorePointer(
                              child: WoodenCircleButton(
                                icon: Icons.military_tech_rounded,
                                size: 42,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Dải thông báo trạng thái trận đấu gọn gàng
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isPuzzleSolved
                          ? const Color(0xFF2E7D32)
                          : (isAlertBanner
                                ? const Color(0xFFB71C1C)
                                : Colors.black38),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isAlertBanner
                            ? Colors.amberAccent
                            : WoodenColors.goldBorder.withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (state.isAiThinking) ...[
                          const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.amberAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            _getStatusBannerText(state, s),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFECB3),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Khung Bàn cờ trung tâm
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5D3A1A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: WoodenColors.goldBorder,
                              width: 2.2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black54,
                                blurRadius: 14,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: BoardView(state: state),
                        ),
                      ),
                    ),
                  ),
                  // Hàng dưới cùng: Hàng nút tròn dập nổi + Thẻ Kỳ Thủ phía dưới
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: Row(
                      children: [
                        // Nút Quay lại Sảnh Chính
                        WoodenCircleButton(
                          icon: Icons.reply_rounded,
                          tooltip: s.appTitle,
                          size: 44,
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 6),
                        // Nút Đi lại
                        WoodenCircleButton(
                          icon: Icons.undo_rounded,
                          tooltip: s.undo,
                          size: 44,
                          onPressed: canUndo
                              ? () => context.read<GameBloc>().add(
                                  const UndoRequested(),
                                )
                              : null,
                        ),
                        if (!isTwoPlayers && !isSystemPuzzle) ...[
                          const SizedBox(width: 6),
                          // Nút Ép nước
                          WoodenCircleButton(
                            icon: state.isForcingAiMove
                                ? Icons.close_rounded
                                : Icons.edit_rounded,
                            tooltip: state.isForcingAiMove
                                ? s.cancelForce
                                : s.forceMove,
                            size: 44,
                            isHighlighted: state.isForcingAiMove,
                            onPressed: canForce
                                ? () => context.read<GameBloc>().add(
                                    const ForceAiMoveToggled(),
                                  )
                                : null,
                          ),
                        ],
                        if (!isTwoPlayers) ...[
                          const SizedBox(width: 6),
                          // Nút Gợi ý
                          WoodenCircleButton(
                            icon: Icons.lightbulb_rounded,
                            tooltip: s.hint,
                            size: 44,
                            onPressed: canHint
                                ? () => context.read<GameBloc>().add(
                                    const HintRequested(),
                                  )
                                : null,
                          ),
                        ],
                        if (nextPuzzle != null) ...[
                          const SizedBox(width: 6),
                          // Nút Thế tiếp theo
                          WoodenCircleButton(
                            icon: Icons.skip_next_rounded,
                            tooltip: s.nextPuzzle,
                            size: 44,
                            isHighlighted: true,
                            onPressed: () => context.read<GameBloc>().add(
                              PuzzleStarted(nextPuzzle),
                            ),
                          ),
                        ],
                        const Spacer(),
                        // Thẻ Kỳ thủ phía dưới
                        SizedBox(width: 145, child: bottomCard),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
