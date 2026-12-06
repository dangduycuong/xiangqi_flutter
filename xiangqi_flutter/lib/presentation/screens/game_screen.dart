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
    if (state.isAiThinking) {
      final thinkingSkill = state.currentTurn == state.playerSide
          ? AiDifficulty.master.skillLevel
          : state.difficulty.skillLevel;
      return s.aiThinking(thinkingSkill);
    }

    final sideName = state.currentTurn == Side.red ? s.redSide : s.blackSide;
    if (state.isForcingAiMove) return s.forcingAiMove(sideName);

    if (state.activePuzzle != null) {
      final playerWon =
          (state.playerSide == Side.red && state.status == GameStatus.redWon) ||
          (state.playerSide == Side.black &&
              state.status == GameStatus.blackWon);
      final playerLost =
          (state.playerSide == Side.red &&
              state.status == GameStatus.blackWon) ||
          (state.playerSide == Side.black && state.status == GameStatus.redWon);

      if (playerWon) return s.puzzleSolved;
      if (playerLost) {
        if (state.puzzleMovesLeft != null && state.puzzleMovesLeft! <= 0) {
          return s.outOfMovesDefeat;
        }
        return s.aiWon;
      }
      if (state.status == GameStatus.check) {
        return '${s.checkAlert} ($sideName)';
      }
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

  Widget _buildLabeledCircleButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    bool isHighlighted = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WoodenCircleButton(
          icon: icon,
          size: 44,
          isHighlighted: isHighlighted,
          onPressed: onPressed,
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            color: onPressed != null ? const Color(0xFFFFECB3) : Colors.white38,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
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
            isPuzzleMode &&
            ((state.playerSide == Side.red &&
                    state.status == GameStatus.redWon) ||
                (state.playerSide == Side.black &&
                    state.status == GameStatus.blackWon));
        final nextPuzzle = isPuzzleSolved
            ? _getNextPuzzle(state.activePuzzle!)
            : null;

        final isAlertBanner =
            !isPuzzleSolved &&
            (state.status == GameStatus.check ||
                state.status == GameStatus.redWon ||
                state.status == GameStatus.blackWon ||
                state.isForcingAiMove);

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

        final blackCard = PlayerBannerCard(
          name: s.blackSide,
          subtitle: isTwoPlayers
              ? s.blackSide
              : (state.playerSide == Side.black ? 'YOU' : 'AI'),
          generalChar: '將',
          generalColor: const Color(0xFF1E1E1E),
          isTurn: state.currentTurn == Side.black,
          clockText: hasClock ? _formatClock(state.blackSecondsLeft) : null,
          isAvatarOnLeft: true,
        );

        final redCard = PlayerBannerCard(
          name: s.redSide,
          subtitle: isTwoPlayers
              ? s.redSide
              : (state.playerSide == Side.red ? 'YOU' : 'AI'),
          generalChar: '帥',
          generalColor: const Color(0xFFB71C1C),
          isTurn: state.currentTurn == Side.red,
          clockText: hasClock ? _formatClock(state.redSecondsLeft) : null,
          isAvatarOnLeft: false,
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
                  // HÀNG 1: 2 Thẻ Quân Đen & Quân Đỏ đối xứng 50/50
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Expanded(child: blackCard),
                        const SizedBox(width: 10),
                        Expanded(child: redCard),
                      ],
                    ),
                  ),

                  // HÀNG 2: Biển hiệu gỗ cổ phong tràn viền, bo tròn cân đối
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: isAlertBanner
                          ? const LinearGradient(
                              colors: [Color(0xFFC62828), Color(0xFF7F0000)],
                            )
                          : const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                WoodenColors.woodLight,
                                WoodenColors.woodMid,
                              ],
                            ),
                      border: Border.all(
                        color: isAlertBanner
                            ? Colors.amberAccent
                            : WoodenColors.goldBorder,
                        width: 2.0,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          offset: Offset(0, 3),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (state.isAiThinking) ...[
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Text(
                                _getStatusBannerText(state, s),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isPuzzleSolved
                                      ? const Color(0xFF0D5302)
                                      : (isAlertBanner
                                            ? const Color(0xFFFFECB3)
                                            : WoodenColors.textDarkBrown),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'serif',
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (state.activePuzzle?.maxMoves != null &&
                            state.puzzleMovesLeft != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            s.puzzleMovesProgress(
                              state.activePuzzle!.maxMoves!,
                              state.puzzleMovesLeft!,
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isAlertBanner
                                  ? Colors.amberAccent
                                  : (state.puzzleMovesLeft! <= 1
                                        ? const Color(0xFFB71C1C)
                                        : WoodenColors.woodDark),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // HÀNG 3: Khung Bàn cờ trung tâm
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
                  // HÀNG 4: Các nút thao tác ván cờ (bao gồm nút Home ở đầu hàng)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildLabeledCircleButton(
                          icon: Icons.home_rounded,
                          label: switch (state.language) {
                            AppLanguage.vi => 'Trang chủ',
                            AppLanguage.en => 'Home',
                            AppLanguage.zhHans => '主页',
                            AppLanguage.zhHant => '主頁',
                            AppLanguage.ja => 'ホーム',
                            AppLanguage.ko => '홈',
                          },
                          onPressed: () => Navigator.pop(context),
                        ),

                        _buildLabeledCircleButton(
                          icon: Icons.undo_rounded,
                          label: s.undo,
                          onPressed: canUndo
                              ? () => context.read<GameBloc>().add(
                                  const UndoRequested(),
                                )
                              : null,
                        ),
                        if (!isTwoPlayers && !isSystemPuzzle)
                          _buildLabeledCircleButton(
                            icon: state.isForcingAiMove
                                ? Icons.close_rounded
                                : Icons.edit_rounded,
                            label: state.isForcingAiMove
                                ? s.cancelForce
                                : s.forceMove,
                            isHighlighted: state.isForcingAiMove,
                            onPressed: canForce
                                ? () => context.read<GameBloc>().add(
                                    const ForceAiMoveToggled(),
                                  )
                                : null,
                          ),
                        if (!isTwoPlayers)
                          _buildLabeledCircleButton(
                            icon: Icons.lightbulb_rounded,
                            label: s.hint,
                            onPressed: canHint
                                ? () => context.read<GameBloc>().add(
                                    const HintRequested(),
                                  )
                                : null,
                          ),
                        _buildLabeledCircleButton(
                          icon: Icons.swap_vert_rounded,
                          label: switch (state.language) {
                            AppLanguage.vi => 'Đảo cờ',
                            AppLanguage.en => 'Flip',
                            AppLanguage.zhHans => '翻转',
                            AppLanguage.zhHant => '翻轉',
                            AppLanguage.ja => '反転',
                            AppLanguage.ko => '반전',
                          },
                          onPressed: () => context.read<GameBloc>().add(
                            const BoardFlipped(),
                          ),
                        ),

                        if (!isTwoPlayers)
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
                                        Expanded(
                                          child: Text(
                                            s.difficultyNameOnly(
                                              diff.skillLevel,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: diff == state.difficulty
                                                  ? Colors.amberAccent
                                                  : Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          s.difficultyStars(diff.skillLevel),
                                          style: TextStyle(
                                            color: diff == state.difficulty
                                                ? Colors.amberAccent
                                                : Colors.amber.shade200,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            child: IgnorePointer(
                              child: _buildLabeledCircleButton(
                                icon: Icons.military_tech_rounded,
                                label: switch (state.language) {
                                  AppLanguage.vi => 'Cấp độ',
                                  AppLanguage.en => 'Level',
                                  AppLanguage.zhHans => '难度',
                                  AppLanguage.zhHant => '難度',
                                  AppLanguage.ja => 'レベル',
                                  AppLanguage.ko => '난이도',
                                },
                                onPressed: () {},
                              ),
                            ),
                          ),
                        if (nextPuzzle != null)
                          _buildLabeledCircleButton(
                            icon: Icons.skip_next_rounded,
                            label: s.nextPuzzle,
                            isHighlighted: false,
                            onPressed: () => context.read<GameBloc>().add(
                              PuzzleStarted(nextPuzzle),
                            ),
                          ),

                        if (isPuzzleMode &&
                            (state.status == GameStatus.redWon ||
                                state.status == GameStatus.blackWon))
                          _buildLabeledCircleButton(
                            icon: Icons.replay_rounded,
                            label: switch (state.language) {
                              AppLanguage.vi => 'Chơi lại',
                              AppLanguage.en => 'Retry',
                              AppLanguage.zhHans => '重玩',
                              AppLanguage.zhHant => '重玩',
                              AppLanguage.ja => 'リトライ',
                              AppLanguage.ko => '다시하기',
                            },
                            isHighlighted: false,
                            onPressed: () => context.read<GameBloc>().add(
                              PuzzleStarted(state.activePuzzle!),
                            ),
                          ),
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
