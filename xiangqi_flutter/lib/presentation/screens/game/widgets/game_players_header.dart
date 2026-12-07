import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class GamePlayersHeader extends StatelessWidget {
  final GameState state;
  final AppStrings strings;

  const GamePlayersHeader({
    super.key,
    required this.state,
    required this.strings,
  });

  String _formatClock(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final isTwoPlayers = state.gameMode == GameMode.twoPlayers;
    final isPuzzleMode = state.activePuzzle != null;
    final hasClock = state.timeLimit != TimeLimit.unlimited && !isPuzzleMode;

    final blackCard = PlayerBannerCard(
      name: strings.blackSide,
      subtitle: isTwoPlayers
          ? strings.blackSide
          : (state.playerSide == Side.black ? 'YOU' : 'AI'),
      generalChar: '將',
      generalColor: const Color(0xFF1E1E1E),
      isTurn: state.currentTurn == Side.black,
      clockText: hasClock ? _formatClock(state.blackSecondsLeft) : null,
      isAvatarOnLeft: true,
    );

    final redCard = PlayerBannerCard(
      name: strings.redSide,
      subtitle: isTwoPlayers
          ? strings.redSide
          : (state.playerSide == Side.red ? 'YOU' : 'AI'),
      generalChar: '帥',
      generalColor: const Color(0xFFB71C1C),
      isTurn: state.currentTurn == Side.red,
      clockText: hasClock ? _formatClock(state.redSecondsLeft) : null,
      isAvatarOnLeft: false,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Expanded(child: blackCard),
          const SizedBox(width: 10),
          Expanded(child: redCard),
        ],
      ),
    );
  }
}
