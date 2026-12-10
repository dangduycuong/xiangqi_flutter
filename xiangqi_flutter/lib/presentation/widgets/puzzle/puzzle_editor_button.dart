import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/board_editor_screen.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class PuzzleEditorButton extends StatelessWidget {
  final String label;
  final AppLanguage language;
  final VoidCallback? onPlayStarted;

  const PuzzleEditorButton({
    super.key,
    required this.label,
    required this.language,
    this.onPlayStarted,
  });

  @override
  Widget build(BuildContext context) {
    return WoodenActionButton(
      label: label,
      icon: Icons.edit_note_rounded,
      fontSize: 14,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      onTap: () {
        final bloc = context.read<GameBloc>();
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: BoardEditorScreen(
                language: language,
                onPlayStarted: onPlayStarted,
              ),
            ),
          ),
        );
      },
    );
  }
}
