import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class PuzzleGridItem extends StatelessWidget {
  final int index;
  final XiangqiPuzzle puzzle;
  final AppLanguage language;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const PuzzleGridItem({
    super.key,
    required this.index,
    required this.puzzle,
    required this.language,
    required this.onTap,
    this.onLongPress,
  });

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
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: WoodenColors.panelCream.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: WoodenColors.woodMid.withValues(alpha: 0.45),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [WoodenColors.woodLight, WoodenColors.woodMid],
                ),
                border: Border.all(color: WoodenColors.woodDark, width: 1.6),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    offset: Offset(0, 2),
                    blurRadius: 3,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: WoodenColors.textDarkBrown,
                    size: 14,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 0.5,
                    ),
                    decoration: BoxDecoration(
                      color: WoodenColors.woodDeepBottom,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: WoodenColors.textGoldCream,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                puzzle.title(language),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: WoodenColors.textDarkBrown,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  height: 1.15,
                ),
              ),
            ),
            if (puzzle.maxMoves != null) ...[
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  color: WoodenColors.crimson.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: WoodenColors.crimson.withValues(alpha: 0.5),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  _formatMoveLimitBadge(language, puzzle.maxMoves!),
                  style: const TextStyle(
                    color: WoodenColors.crimson,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
