import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class PuzzleCategorySelector extends StatelessWidget {
  final String title;
  final String currentCategoryName;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const PuzzleCategorySelector({
    super.key,
    required this.title,
    required this.currentCategoryName,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: WoodenColors.textDarkBrown,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            fontFamily: 'serif',
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [WoodenColors.woodLight, WoodenColors.woodMid],
            ),
            border: Border.all(color: WoodenColors.woodDark, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: onPrevious,
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: WoodenColors.textDarkBrown,
                  size: 24,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  currentCategoryName,
                  style: const TextStyle(
                    color: WoodenColors.textDarkBrown,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
              InkWell(
                onTap: onNext,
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
    );
  }
}
