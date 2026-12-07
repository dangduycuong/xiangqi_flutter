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
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF9E1C1C),
        foregroundColor: const Color(0xFFFFECB3),
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: WoodenColors.goldBorder, width: 1.8),
        ),
      ),
      onPressed: () {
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
      icon: const Icon(Icons.edit_note_rounded, size: 20),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
      ),
    );
  }
}
