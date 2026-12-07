import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/custom_puzzle_storage.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/board_editor_screen.dart';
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

  String _formatMoveLimitBadge(AppLanguage lang, int maxMoves) {
    return switch (lang) {
      AppLanguage.vi => '$maxMoves nước',
      AppLanguage.en => '$maxMoves moves',
      AppLanguage.zhHans => '$maxMoves 步',
      AppLanguage.zhHant => '$maxMoves 步',
      AppLanguage.ja => '$maxMoves 手',
      AppLanguage.ko => '$maxMoves수',
    };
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
            // Khung bảng gỗ kem cổ điển giống ảnh mẫu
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
                  // Thanh tiêu đề + Bộ chọn cấp độ mũi tên trái/phải
                  Row(
                    children: [
                      Text(
                        s.endgamePuzzles,
                        style: const TextStyle(
                          color: WoodenColors.textDarkBrown,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'serif',
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [
                              WoodenColors.woodLight,
                              WoodenColors.woodMid,
                            ],
                          ),
                          border: Border.all(
                            color: WoodenColors.woodDark,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () => _cycleCategory(-1),
                              child: const Icon(
                                Icons.chevron_left_rounded,
                                color: WoodenColors.textDarkBrown,
                                size: 24,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                categoryNames[_selectedTab],
                                style: const TextStyle(
                                  color: WoodenColors.textDarkBrown,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => _cycleCategory(1),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                color: WoodenColors.textDarkBrown,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Khung lưới các huy hiệu thế cờ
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
                                return GestureDetector(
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
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Huy hiệu tròn ngôi sao đánh số
                                      Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              WoodenColors.woodLight,
                                              WoodenColors.woodMid,
                                            ],
                                          ),
                                          border: Border.all(
                                            color: WoodenColors.woodDark,
                                            width: 2,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black26,
                                              offset: Offset(0, 3),
                                              blurRadius: 3,
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              color: Color(0xFF4A2508),
                                              size: 20,
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 1,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF3E1F08),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                '${index + 1}',
                                                style: const TextStyle(
                                                  color: Color(0xFFFFECB3),
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        puzzle.title(widget.language),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: WoodenColors.textDarkBrown,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (puzzle.maxMoves != null) ...[
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF8E1C1C)
                                                .withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFF8E1C1C)
                                                  .withValues(alpha: 0.5),
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Text(
                                            _formatMoveLimitBadge(
                                              widget.language,
                                              puzzle.maxMoves!,
                                            ),
                                            style: const TextStyle(
                                              color: Color(0xFF8E1C1C),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Nút mở Xếp Bàn Cờ bên dưới bảng
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9E1C1C),
                      foregroundColor: const Color(0xFFFFECB3),
                      elevation: 4,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: const BorderSide(
                          color: WoodenColors.goldBorder,
                          width: 1.8,
                        ),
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
                              language: widget.language,
                              onPlayStarted: widget.onPuzzleSelected,
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_note_rounded, size: 20),
                    label: Text(
                      s.customBoardEditor,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Nút X tròn góc trên bên phải giống hệt ảnh mẫu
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
