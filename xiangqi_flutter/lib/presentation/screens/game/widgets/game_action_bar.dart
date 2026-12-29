import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/customize_revealed_piece_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game/new_game_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class GameActionBar extends StatelessWidget {
  final GameState state;
  final AppStrings strings;
  final AppLanguage language;

  const GameActionBar({
    super.key,
    required this.state,
    required this.strings,
    required this.language,
  });

  XiangqiPuzzle? _getNextPuzzle(XiangqiPuzzle current) {
    final list = PuzzleConstants.puzzles;
    final idx = list.indexWhere((p) => p.id == current.id);
    if (idx != -1 && idx + 1 < list.length) {
      return list[idx + 1];
    }
    return null;
  }

  Widget _buildLabeledCircleButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    bool isHighlighted = false,
  }) {
    return SizedBox(
      width: 56,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WoodenCircleButton(
            icon: icon,
            size: 44,
            isHighlighted: isHighlighted,
            onPressed: onPressed,
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 14,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: onPressed == null
                      ? Colors.white38
                      : (isHighlighted
                            ? const Color(0xFFFFD54F)
                            : WoodenColors.textGoldCream),
                  fontSize: 10.5,
                  fontWeight: isHighlighted ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTwoPlayers = state.gameMode == GameMode.twoPlayers;
    final isPuzzleMode = state.activePuzzle != null;
    final isSystemPuzzle = isPuzzleMode && !state.activePuzzle!.isCustom;
    final isPuzzleSolved =
        isPuzzleMode &&
        ((state.playerSide == Side.red && state.status == GameStatus.redWon) ||
            (state.playerSide == Side.black &&
                state.status == GameStatus.blackWon));
    final nextPuzzle = isPuzzleSolved
        ? _getNextPuzzle(state.activePuzzle!)
        : null;

    final selectedPiece = state.selectedIndex != null
        ? state.board[state.selectedIndex!]
        : null;
    final canCustomizeRevealed =
        state.isMysteryMode &&
        !state.isAiThinking &&
        selectedPiece != null &&
        !selectedPiece.isFaceDown &&
        selectedPiece.type != PieceType.general;

    final canUndo =
        !state.isAiThinking &&
        !state.isForcingAiMove &&
        (isTwoPlayers
            ? state.fenHistory.length >= 2
            : state.fenHistory.length >= (state.isPlayerFirst ? 2 : 3));
    final canHint =
        !state.isAiThinking &&
        !state.isForcingAiMove &&
        (isTwoPlayers || state.currentTurn == state.playerSide) &&
        state.status != GameStatus.redWon &&
        state.status != GameStatus.blackWon;
    final canForce =
        !state.isAiThinking &&
        !isSystemPuzzle &&
        (state.isForcingAiMove || state.fenHistory.length >= 2) &&
        state.status != GameStatus.redWon &&
        state.status != GameStatus.blackWon;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _buildLabeledCircleButton(
            icon: Icons.home_rounded,
            label: switch (language) {
              AppLanguage.vi => 'Trang chủ',
              AppLanguage.en => 'Home',
              AppLanguage.zhHans => '主页',
              AppLanguage.zhHant => '主頁',
              AppLanguage.ja => 'ホーム',
              AppLanguage.ko => '홈',
            },
            onPressed: () => Navigator.pop(context),
          ),
          if (!isPuzzleMode)
            _buildLabeledCircleButton(
              icon: Icons.add_circle_outline_rounded,
              label: switch (language) {
                AppLanguage.vi => 'Ván mới',
                AppLanguage.en => 'New Game',
                AppLanguage.zhHans => '新局',
                AppLanguage.zhHant => '新局',
                AppLanguage.ja => '新規対局',
                AppLanguage.ko => '새 대국',
              },
              onPressed: state.isAiThinking
                  ? null
                  : () => NewGameDialog.show(
                      context,
                      state,
                      language: language,
                      forcedMysteryMode: state.isMysteryMode,
                    ),
            ),
          _buildLabeledCircleButton(
            icon: Icons.undo_rounded,
            label: strings.undo,
            onPressed: canUndo
                ? () => context.read<GameBloc>().add(const UndoRequested())
                : null,
          ),
          if (state.isMysteryMode)
            _buildLabeledCircleButton(
              icon: Icons.published_with_changes_rounded,
              label: switch (language) {
                AppLanguage.vi => 'Đổi quân',
                AppLanguage.en => 'Swap Piece',
                AppLanguage.zhHans => '换子',
                AppLanguage.zhHant => '換子',
                AppLanguage.ja => '駒変更',
                AppLanguage.ko => '기물변경',
              },
              isHighlighted: false,
              onPressed: canCustomizeRevealed
                  ? () async {
                      final idx = state.selectedIndex!;
                      final chosenType =
                          await CustomizeRevealedPieceDialog.show(
                            context,
                            currentPiece: selectedPiece,
                            currentPieceIndex: idx,
                            board: state.board,
                            capturedPieces: state.capturedPieces,
                            language: language,
                          );
                      if (chosenType != null && context.mounted) {
                        context.read<GameBloc>().add(
                          RevealedPieceChanged(index: idx, newType: chosenType),
                        );
                      }
                    }
                  : null,
            ),
          if (!isTwoPlayers && !isSystemPuzzle)
            _buildLabeledCircleButton(
              icon: state.isForcingAiMove
                  ? Icons.close_rounded
                  : Icons.edit_rounded,
              label: state.isForcingAiMove
                  ? strings.cancelForce
                  : strings.forceMove,
              isHighlighted: state.isForcingAiMove,
              onPressed: canForce
                  ? () =>
                        context.read<GameBloc>().add(const ForceAiMoveToggled())
                  : null,
            ),
          _buildLabeledCircleButton(
            icon: Icons.lightbulb_rounded,
            label: strings.hint,
            onPressed: canHint
                ? () => context.read<GameBloc>().add(const HintRequested())
                : null,
          ),
          _buildLabeledCircleButton(
            icon: Icons.swap_vert_rounded,
            label: switch (language) {
              AppLanguage.vi => 'Đảo cờ',
              AppLanguage.en => 'Flip',
              AppLanguage.zhHans => '翻转',
              AppLanguage.zhHant => '翻轉',
              AppLanguage.ja => '反転',
              AppLanguage.ko => '반전',
            },
            onPressed: () => context.read<GameBloc>().add(const BoardFlipped()),
          ),
          if (!isTwoPlayers)
            PopupMenuButton<AiDifficulty>(
              color: const Color(0xFF3E2716),
              initialValue: state.difficulty,
              onSelected: (diff) =>
                  context.read<GameBloc>().add(DifficultyChanged(diff)),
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
                              strings.difficultyNameOnly(diff.skillLevel),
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
                            strings.difficultyStars(diff.skillLevel),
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
                  label: switch (language) {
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
              label: strings.nextPuzzle,
              isHighlighted: false,
              onPressed: () =>
                  context.read<GameBloc>().add(PuzzleStarted(nextPuzzle)),
            ),
          if (isPuzzleMode &&
              (state.status == GameStatus.redWon ||
                  state.status == GameStatus.blackWon))
            _buildLabeledCircleButton(
              icon: Icons.replay_rounded,
              label: switch (language) {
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
    );
  }
}
