import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/custom_puzzle_storage.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class SavePuzzleDialog extends StatefulWidget {
  final AppStrings strings;
  final String fen;
  final int? maxMoves;

  const SavePuzzleDialog({
    super.key,
    required this.strings,
    required this.fen,
    required this.maxMoves,
  });

  static Future<bool?> show(
    BuildContext context, {
    required AppStrings strings,
    required String fen,
    required int? maxMoves,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) =>
          SavePuzzleDialog(strings: strings, fen: fen, maxMoves: maxMoves),
    );
  }

  @override
  State<SavePuzzleDialog> createState() => _SavePuzzleDialogState();
}

class _SavePuzzleDialogState extends State<SavePuzzleDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WoodenDialogShell(
      maxWidth: 380,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      onClose: () => Navigator.pop(context, false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.strings.savePuzzle,
            style: WoodenTextStyles.dialogTitle.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            style: const TextStyle(
              color: WoodenColors.textDarkBrown,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: WoodenColors.panelInner,
              hintText: widget.strings.puzzleNameHint,
              hintStyle: TextStyle(
                color: WoodenColors.textDarkBrown.withValues(alpha: 0.5),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: WoodenColors.woodMid),
              ),
            ),
          ),
          const SizedBox(height: 16),
          WoodenActionButton(
            label: widget.strings.savePuzzle,
            icon: Icons.bookmark_add_rounded,
            variant: WoodenButtonVariant.primary,
            expand: true,
            fontSize: 15,
            padding: const EdgeInsets.symmetric(vertical: 11),
            onTap: () async {
              await CustomPuzzleStorage.savePuzzle(
                title: _controller.text,
                fen: widget.fen,
                maxMoves: widget.maxMoves,
              );
              if (context.mounted) Navigator.pop(context, true);
            },
          ),
        ],
      ),
    );
  }
}
