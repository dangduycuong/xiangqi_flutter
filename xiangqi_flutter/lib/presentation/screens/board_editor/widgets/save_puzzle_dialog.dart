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
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              decoration: BoxDecoration(
                color: WoodenColors.panelCream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: WoodenColors.woodMid, width: 5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.strings.savePuzzle,
                    style: const TextStyle(
                      color: WoodenColors.textDarkBrown,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'serif',
                    ),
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
                      fillColor: const Color(0xFFE7D0A9),
                      hintText: widget.strings.puzzleNameHint,
                      hintStyle: TextStyle(
                        color: WoodenColors.textDarkBrown.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: WoodenColors.woodMid,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      await CustomPuzzleStorage.savePuzzle(
                        title: _controller.text,
                        fen: widget.fen,
                        maxMoves: widget.maxMoves,
                      );
                      if (context.mounted) Navigator.pop(context, true);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          colors: [
                            WoodenColors.woodLight,
                            WoodenColors.woodMid,
                          ],
                        ),
                        border: Border.all(
                          color: WoodenColors.woodDark,
                          width: 1.8,
                        ),
                      ),
                      child: Text(
                        widget.strings.savePuzzle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: WoodenColors.textDarkBrown,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -12,
              right: -10,
              child: WoodenCircleButton(
                icon: Icons.close_rounded,
                size: 38,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
