import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/custom_puzzle_storage.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor_screen.dart';

class PuzzleDialog extends StatefulWidget {
  final AppLanguage language;

  const PuzzleDialog({super.key, required this.language});

  static Future<void> show(BuildContext context, AppLanguage language) {
    final bloc = context.read<GameBloc>();
    return showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: PuzzleDialog(language: language),
      ),
    );
  }

  @override
  State<PuzzleDialog> createState() => _PuzzleDialogState();
}

class _PuzzleDialogState extends State<PuzzleDialog> {
  // 0: Cơ bản, 1: Trung cấp, 2: Cao cấp, 3: Thế cờ của tôi
  int _selectedTab = 0;
  PuzzleList _customPuzzles = [];

  @override
  void initState() {
    super.initState();
    _loadCustomPuzzles();
  }

  Future<void> _loadCustomPuzzles() async {
    final list = await CustomPuzzleStorage.loadPuzzles();
    if (mounted) {
      setState(() => _customPuzzles = list);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);

    final PuzzleList displayedPuzzles = switch (_selectedTab) {
      0 =>
        PuzzleConstants.puzzles
            .where((p) => p.difficulty == PuzzleDifficulty.easy)
            .toList(),
      1 =>
        PuzzleConstants.puzzles
            .where((p) => p.difficulty == PuzzleDifficulty.medium)
            .toList(),
      2 =>
        PuzzleConstants.puzzles
            .where((p) => p.difficulty == PuzzleDifficulty.hard)
            .toList(),
      _ => _customPuzzles,
    };

    return AlertDialog(
      backgroundColor: const Color(0xFF3E2716),
      title: Row(
        children: [
          const Icon(Icons.extension_rounded, color: Color(0xFFFFCA28)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              s.endgamePuzzles,
              style: const TextStyle(
                color: Color(0xFFFFECB3),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildTabChip(s.puzzleEasy, 0),
                _buildTabChip(s.puzzleMedium, 1),
                _buildTabChip(s.puzzleHard, 2),
                _buildTabChip(s.myCustomPuzzles, 3),
              ],
            ),
            const SizedBox(height: 12),
            if (displayedPuzzles.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  s.noCustomPuzzlesYet,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: displayedPuzzles.length,
                  separatorBuilder: (_, _) =>
                      const Divider(color: Colors.white12, height: 1),
                  itemBuilder: (context, index) {
                    final puzzle = displayedPuzzles[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: Colors.amber.shade800,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        puzzle.title(widget.language),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        puzzle.hint(widget.language),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                      trailing: _selectedTab == 3
                          ? IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              onPressed: () async {
                                await CustomPuzzleStorage.deletePuzzle(
                                  puzzle.id,
                                );
                                await _loadCustomPuzzles();
                              },
                            )
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        context.read<GameBloc>().add(PuzzleStarted(puzzle));
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      actions: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final bloc = context.read<GameBloc>();
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: bloc,
                  child: BoardEditorScreen(language: widget.language),
                ),
              ),
            );
          },
          icon: const Icon(Icons.edit_note_rounded, size: 20),
          label: Text(s.customBoardEditor),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel, style: const TextStyle(color: Colors.white54)),
        ),
      ],
    );
  }

  Widget _buildTabChip(String label, int tabIndex) {
    final isSelected = _selectedTab == tabIndex;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedTab = tabIndex),
      selectedColor: Colors.amber.shade700,
      backgroundColor: const Color(0xFF2C1E12),
      checkmarkColor: Colors.white,
      side: BorderSide(color: isSelected ? Colors.amberAccent : Colors.white24),
    );
  }
}
