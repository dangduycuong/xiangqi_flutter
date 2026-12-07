import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/board_editor_screen.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game/new_game_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/puzzle_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class HomeMenuList extends StatelessWidget {
  final GameState state;
  final AppStrings strings;
  final VoidCallback onOpenGameScreen;

  const HomeMenuList({
    super.key,
    required this.state,
    required this.strings,
    required this.onOpenGameScreen,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        children: [
          WoodenMenuBanner(
            title: strings.vsAiMode,
            badgeText: '將',
            badgeColor: const Color(0xFF1E1E1E),
            trailingIcon: Icons.smart_toy_rounded,
            onTap: () async {
              await NewGameDialog.show(
                context,
                state.copyWith(gameMode: GameMode.vsAi),
                onStarted: onOpenGameScreen,
              );
            },
          ),
          WoodenMenuBanner(
            title: strings.twoPlayersMode,
            badgeText: '帥',
            badgeColor: const Color(0xFFB71C1C),
            trailingIcon: Icons.people_alt_rounded,
            onTap: () async {
              await NewGameDialog.show(
                context,
                state.copyWith(gameMode: GameMode.twoPlayers),
                onStarted: onOpenGameScreen,
              );
            },
          ),
          WoodenMenuBanner(
            title: strings.endgamePuzzles,
            badgeText: '砲',
            badgeColor: const Color(0xFFB71C1C),
            trailingIcon: Icons.extension_rounded,
            onTap: () {
              PuzzleDialog.show(
                context,
                state.language,
                onPuzzleSelected: onOpenGameScreen,
              );
            },
          ),
          WoodenMenuBanner(
            title: strings.customBoardEditor,
            badgeText: '車',
            badgeColor: const Color(0xFF1E1E1E),
            trailingIcon: Icons.edit_note_rounded,
            onTap: () {
              final bloc = context.read<GameBloc>();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: bloc,
                    child: BoardEditorScreen(
                      language: state.language,
                      onPlayStarted: onOpenGameScreen,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
