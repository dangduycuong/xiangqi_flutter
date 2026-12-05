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

  String _getStatusText(GameState state, AppStrings s) {
    if (state.isAiThinking) return s.aiThinking;

    final sideName = state.currentTurn == Side.red ? s.redSide : s.blackSide;

    if (state.isForcingAiMove) return s.forcingAiMove(sideName);

    if (state.activePuzzle != null) {
      if (state.status == GameStatus.redWon) return s.puzzleSolved;
      if (state.status == GameStatus.blackWon) return s.aiWon;
      if (state.status == GameStatus.check)
        return '${s.checkAlert} ($sideName)';
      return s.yourTurn(sideName);
    }

    if (state.gameMode == GameMode.twoPlayers) {
      if (state.status == GameStatus.redWon)
        return '${s.redSide} - ${s.youWon}';
      if (state.status == GameStatus.blackWon) {
        return '${s.blackSide} - ${s.youWon}';
      }
      if (state.status == GameStatus.check)
        return '${s.checkAlert} ($sideName)';
      return sideName;
    }

    final isPlayerWon =
        (state.status == GameStatus.redWon && state.playerSide == Side.red) ||
        (state.status == GameStatus.blackWon && state.playerSide == Side.black);
    final isAiWon =
        (state.status == GameStatus.redWon && state.playerSide == Side.black) ||
        (state.status == GameStatus.blackWon && state.playerSide == Side.red);

    if (isPlayerWon) return s.youWon;
    if (isAiWon) return s.aiWon;
    if (state.status == GameStatus.check) return '${s.checkAlert} ($sideName)';

    return state.currentTurn == state.playerSide
        ? s.yourTurn(sideName)
        : s.aiTurn(sideName);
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

        final isCheckOrEnd =
            state.status == GameStatus.check ||
            state.status == GameStatus.redWon ||
            state.status == GameStatus.blackWon;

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

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [Color(0xFF432818), Color(0xFF1F1209)],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Thanh tiêu đề kiểu Game Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.shield_moon,
                          color: Color(0xFFFFCA28),
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.appTitle,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFECB3),
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        // Nút mở Kho Cờ Thế
                        IconButton(
                          icon: const Icon(
                            Icons.extension_rounded,
                            color: Color(0xFFFFCA28),
                          ),
                          tooltip: s.endgamePuzzles,
                          onPressed: () =>
                              PuzzleDialog.show(context, state.language),
                        ),
                        // Nút chọn Ngôn ngữ (VN / EN / 简 / 繁)
                        PopupMenuButton<AppLanguage>(
                          tooltip: 'Language',
                          color: const Color(0xFF3E2716),
                          onSelected: (lang) => context.read<GameBloc>().add(
                            LanguageChanged(lang),
                          ),
                          itemBuilder: (_) => AppLanguage.values
                              .map(
                                (lang) => PopupMenuItem(
                                  value: lang,
                                  child: Row(
                                    children: [
                                      Text(
                                        lang.flag,
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        lang.label,
                                        style: TextStyle(
                                          color: lang == state.language
                                              ? const Color(0xFFFFCA28)
                                              : Colors.white,
                                          fontWeight: lang == state.language
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFCA28)
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              '${state.language.flag} ${state.language.label}',
                              style: const TextStyle(
                                color: Color(0xFFFFECB3),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        IconButton(
                          icon: Icon(
                            state.isSoundEnabled
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: const Color(0xFFFFECB3),
                          ),
                          onPressed: () => context.read<GameBloc>().add(
                            const SoundToggled(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.swap_vert_rounded,
                            color: Color(0xFFFFECB3),
                          ),
                          onPressed: () => context.read<GameBloc>().add(
                            const BoardFlipped(),
                          ),
                        ),
                        if (!isTwoPlayers && !isSystemPuzzle)
                          PopupMenuButton(
                            icon: const Icon(
                              Icons.military_tech_rounded,
                              color: Color(0xFFFFCA28),
                            ),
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
                                          color: const Color(0xFFFFCA28),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          s.difficultyLabel(diff.skillLevel),
                                          style: TextStyle(
                                            color: diff == state.difficulty
                                                ? const Color(0xFFFFCA28)
                                                : Colors.white,
                                            fontWeight: diff == state.difficulty
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                  // Thẻ trạng thái trận đấu kiểu Banner Game
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isPuzzleSolved
                          ? const Color(0xFF2E7D32).withValues(alpha: 0.9)
                          : (isCheckOrEnd
                                ? const Color(0xFFB71C1C)
                                      .withValues(alpha: 0.85)
                                : Colors.black38),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCheckOrEnd
                            ? const Color(0xFFFFD54F)
                            : const Color(0xFF8D6E63).withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          isPuzzleMode
                              ? (state.activePuzzle!.isCustom
                                    ? '${state.activePuzzle!.title(state.language)}  •  ${s.difficultyLabel(state.difficulty.skillLevel)}'
                                    : '${s.endgamePuzzles}: ${state.activePuzzle!.title(state.language)}')
                              : (isTwoPlayers
                                    ? s.twoPlayersMode
                                    : '${s.difficultyLabel(state.difficulty.skillLevel)}  •  ${state.playerSide == Side.red ? s.redSide : s.blackSide}'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (state.isAiThinking) ...[
                              const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFFFD54F),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              _getStatusText(state, s),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        if (state.timeLimit != TimeLimit.unlimited &&
                            !isPuzzleMode) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _ClockBadge(
                                label: s.redSide,
                                timeText: _formatClock(state.redSecondsLeft),
                                isActive: state.currentTurn == Side.red,
                                color: Colors.redAccent,
                              ),
                              const SizedBox(width: 14),
                              _ClockBadge(
                                label: s.blackSide,
                                timeText: _formatClock(state.blackSecondsLeft),
                                isActive: state.currentTurn == Side.black,
                                color: Colors.grey.shade300,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Khung Bàn cờ viền gỗ cổ phong
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5D3A1A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFD4A359),
                              width: 2.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.65),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: BoardView(state: state),
                        ),
                      ),
                    ),
                  ),
                  // Thanh nút điều khiển kiểu Game Button 3D
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _GameActionButton(
                          icon: Icons.undo_rounded,
                          label: s.undo,
                          baseColor: const Color(0xFF5D4037),
                          onPressed: canUndo
                              ? () => context.read<GameBloc>().add(
                                  const UndoRequested(),
                                )
                              : null,
                        ),
                        if (!isTwoPlayers && !isSystemPuzzle)
                          _GameActionButton(
                            icon: state.isForcingAiMove
                                ? Icons.close_rounded
                                : Icons.edit_rounded,
                            label: state.isForcingAiMove
                                ? s.cancelForce
                                : s.forceMove,
                            baseColor: state.isForcingAiMove
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFF455A64),
                            onPressed: canForce
                                ? () => context.read<GameBloc>().add(
                                    const ForceAiMoveToggled(),
                                  )
                                : null,
                          ),
                        if (!isTwoPlayers)
                          _GameActionButton(
                            icon: Icons.lightbulb_rounded,
                            label: s.hint,
                            baseColor: const Color(0xFFE65100),
                            onPressed: canHint
                                ? () => context.read<GameBloc>().add(
                                    const HintRequested(),
                                  )
                                : null,
                          ),
                        if (nextPuzzle != null)
                          _GameActionButton(
                            icon: Icons.skip_next_rounded,
                            label: s.nextPuzzle,
                            baseColor: const Color(0xFF2E7D32),
                            onPressed: () => context.read<GameBloc>().add(
                              PuzzleStarted(nextPuzzle),
                            ),
                          ),
                        _GameActionButton(
                          icon: Icons.refresh_rounded,
                          label: s.newGame,
                          baseColor: const Color(0xFF1565C0),
                          onPressed: !state.isAiThinking
                              ? () => NewGameDialog.show(context, state)
                              : null,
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

class _GameActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color baseColor;
  final VoidCallback? onPressed;
  const _GameActionButton({
    required this.icon,
    required this.label,
    required this.baseColor,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isEnabled ? baseColor : Colors.white10,
        foregroundColor: isEnabled ? Colors.white : Colors.white30,
        elevation: isEnabled ? 4 : 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isEnabled ? Colors.white24 : Colors.transparent,
          ),
        ),
      ),
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }
}

class _ClockBadge extends StatelessWidget {
  final String label;
  final String timeText;
  final bool isActive;
  final Color color;
  const _ClockBadge({
    required this.label,
    required this.timeText,
    required this.isActive,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isActive ? Colors.black54 : Colors.black26,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? color : Colors.white12,
          width: isActive ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_rounded, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            '$label: $timeText',
            style: TextStyle(
              color: isActive ? Colors.white : Colors.white60,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
