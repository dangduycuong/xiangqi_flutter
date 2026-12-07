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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [WoodenColors.woodLight, WoodenColors.woodMid],
              ),
              border: Border.all(color: WoodenColors.woodDark, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  offset: Offset(0, 3),
                  blurRadius: 3,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFF4A2508),
                  size: 20,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E1F08),
                    borderRadius: BorderRadius.circular(6),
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
            puzzle.title(language),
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
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF8E1C1C).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF8E1C1C).withValues(alpha: 0.5),
                  width: 0.8,
                ),
              ),
              child: Text(
                _formatMoveLimitBadge(language, puzzle.maxMoves!),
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
  }
}
