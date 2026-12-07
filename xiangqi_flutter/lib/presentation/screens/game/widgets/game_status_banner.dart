import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class GameStatusBanner extends StatelessWidget {
  final GameState state;
  final AppStrings strings;
  final AppLanguage language;
  const GameStatusBanner({
    super.key,
    required this.state,
    required this.strings,
    required this.language,
  });

  String _getStatusBannerText() {
    if (state.isAiThinking) {
      final thinkingSkill = state.currentTurn == state.playerSide
          ? AiDifficulty.master.skillLevel
          : state.difficulty.skillLevel;
      return strings.aiThinking(thinkingSkill);
    }

    final sideName = state.currentTurn == Side.red
        ? strings.redSide
        : strings.blackSide;
    if (state.isForcingAiMove) return strings.forcingAiMove(sideName);

    if (state.activePuzzle != null) {
      final playerWon =
          (state.playerSide == Side.red && state.status == GameStatus.redWon) ||
          (state.playerSide == Side.black &&
              state.status == GameStatus.blackWon);
      final playerLost =
          (state.playerSide == Side.red &&
              state.status == GameStatus.blackWon) ||
          (state.playerSide == Side.black && state.status == GameStatus.redWon);

      if (playerWon) return strings.puzzleSolved;
      if (playerLost) {
        if (state.puzzleMovesLeft != null && state.puzzleMovesLeft! <= 0) {
          return strings.outOfMovesDefeat;
        }
        return strings.aiWon;
      }
      if (state.status == GameStatus.check) {
        return '${strings.checkAlert} ($sideName)';
      }
      return state.activePuzzle!.title(language);
    }

    if (state.status == GameStatus.redWon) {
      return '${strings.redSide} - ${strings.youWon}';
    }
    if (state.status == GameStatus.blackWon) {
      return '${strings.blackSide} - ${strings.youWon}';
    }
    if (state.status == GameStatus.check) {
      return '${strings.checkAlert} ($sideName)';
    }

    return state.gameMode == GameMode.twoPlayers
        ? strings.twoPlayersMode
        : strings.difficultyLabel(state.difficulty.skillLevel);
  }

  @override
  Widget build(BuildContext context) {
    final isPuzzleMode = state.activePuzzle != null;
    final isPuzzleSolved =
        isPuzzleMode &&
        ((state.playerSide == Side.red && state.status == GameStatus.redWon) ||
            (state.playerSide == Side.black &&
                state.status == GameStatus.blackWon));

    final isAlertBanner =
        !isPuzzleSolved &&
        (state.status == GameStatus.check ||
            state.status == GameStatus.redWon ||
            state.status == GameStatus.blackWon ||
            state.isForcingAiMove);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isAlertBanner
            ? const LinearGradient(
                colors: [Color(0xFFC62828), Color(0xFF7F0000)],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [WoodenColors.woodLight, WoodenColors.woodMid],
              ),
        border: Border.all(
          color: isAlertBanner ? Colors.amberAccent : WoodenColors.goldBorder,
          width: 2.0,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black45, offset: Offset(0, 3), blurRadius: 5),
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
                  _getStatusBannerText(),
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
              strings.puzzleMovesProgress(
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
    );
  }
}
