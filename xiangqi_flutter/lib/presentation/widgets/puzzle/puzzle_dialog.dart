import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/custom_puzzle_storage.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/widgets/puzzle/puzzle_category_selector.dart';
import 'package:xiangqi_flutter/presentation/widgets/puzzle/puzzle_editor_button.dart';
import 'package:xiangqi_flutter/presentation/widgets/puzzle/puzzle_grid_item.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class PuzzleDialog extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback? onPuzzleSelected;

  const PuzzleDialog({
    super.key,
    required this.language,
    this.onPuzzleSelected,
  });

  static Future<void> show(
    BuildContext context,
    AppLanguage language, {
    VoidCallback? onPuzzleSelected,
  }) {
    final bloc = context.read<GameBloc>();
    return showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: PuzzleDialog(
          language: language,
          onPuzzleSelected: onPuzzleSelected,
        ),
      ),
    );
  }

  @override
  State<PuzzleDialog> createState() => _PuzzleDialogState();
}

class _PuzzleDialogState extends State<PuzzleDialog> {
  int _selectedTab = 0; // 0: Cơ bản, 1: Trung cấp, 2: Cao cấp, 3: Của tôi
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

  void _cycleCategory(int delta) {
    setState(() {
      _selectedTab = (_selectedTab + delta) % 4;
      if (_selectedTab < 0) _selectedTab += 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);

    final categoryNames = [
      s.puzzleEasy,
      s.puzzleMedium,
      s.puzzleHard,
      s.myCustomPuzzles,
    ];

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

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 540),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              decoration: BoxDecoration(
                color: WoodenColors.panelCream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: WoodenColors.woodMid, width: 5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black87,
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PuzzleCategorySelector(
                    title: s.endgamePuzzles,
                    currentCategoryName: categoryNames[_selectedTab],
                    onPrevious: () => _cycleCategory(-1),
                    onNext: () => _cycleCategory(1),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7D0A9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: WoodenColors.woodMid.withValues(alpha: 0.5),
                        ),
                      ),
                      child: displayedPuzzles.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  s.noCustomPuzzlesYet,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: WoodenColors.textDarkBrown,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    childAspectRatio: 0.78,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 10,
                                  ),
                              itemCount: displayedPuzzles.length,
                              itemBuilder: (context, index) {
                                final puzzle = displayedPuzzles[index];
                                return PuzzleGridItem(
                                  index: index,
                                  puzzle: puzzle,
                                  language: widget.language,
                                  onTap: () {
                                    Navigator.pop(context);
                                    context.read<GameBloc>().add(
                                      PuzzleStarted(puzzle),
                                    );
                                    widget.onPuzzleSelected?.call();
                                  },
                                  onLongPress: _selectedTab == 3
                                      ? () async {
                                          await CustomPuzzleStorage.deletePuzzle(
                                            puzzle.id,
                                          );
                                          await _loadCustomPuzzles();
                                        }
                                      : null,
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  PuzzleEditorButton(
                    label: s.customBoardEditor,
                    language: widget.language,
                    onPlayStarted: widget.onPuzzleSelected,
                  ),
                ],
              ),
            ),
            Positioned(
              top: -12,
              right: -10,
              child: WoodenCircleButton(
                icon: Icons.close_rounded,
                size: 40,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
