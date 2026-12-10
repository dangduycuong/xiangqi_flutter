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
    return GestureDetector(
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6D3B18), Color(0xFF3E1F0B)],
          ),
          border: Border.all(color: WoodenColors.goldBorder, width: 1.8),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              offset: Offset(0, 3),
              blurRadius: 5,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.edit_note_rounded,
              color: Color(0xFFFFECB3),
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFFFECB3),
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
