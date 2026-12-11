import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class EditorTurnControls extends StatelessWidget {
  final AppLanguage language;
  final AppStrings strings;
  final Side firstTurn;
  final int? maxMoves;
  final ValueChanged<Side> onTurnChanged;
  final ValueChanged<int?> onMaxMovesChanged;

  const EditorTurnControls({
    super.key,
    required this.language,
    required this.strings,
    required this.firstTurn,
    required this.maxMoves,
    required this.onTurnChanged,
    required this.onMaxMovesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 10,
            child: _buildTurnButton(
              label: strings.redSide,
              side: Side.red,
              badgeColor: WoodenColors.crimson,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 10,
            child: _buildTurnButton(
              label: strings.blackSide,
              side: Side.black,
              badgeColor: const Color(0xFF1E1E1E),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(flex: 12, child: _buildMoveLimitSelector()),
        ],
      ),
    );
  }

  Widget _buildTurnButton({
    required String label,
    required Side side,
    required Color badgeColor,
  }) {
    final selected = firstTurn == side;
    return GestureDetector(
      onTap: () => onTurnChanged(side),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: selected
              ? const LinearGradient(
                  colors: [WoodenColors.woodLight, WoodenColors.woodMid],
                )
              : null,
          color: selected ? null : Colors.black38,
          border: Border.all(
            color: selected
                ? Colors.amberAccent
                : WoodenColors.goldBorder.withValues(alpha: 0.4),
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 15,
                color: selected ? badgeColor : Colors.white54,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? WoodenColors.textDarkBrown
                      : WoodenColors.textGoldCream,
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoveLimitSelector() {
    final limitLabel = switch (language) {
      AppLanguage.vi => maxMoves == null ? 'Nước: ∞' : 'Tối đa: $maxMoves',
      AppLanguage.en => maxMoves == null ? 'Moves: ∞' : 'Max: $maxMoves',
      AppLanguage.zhHans => maxMoves == null ? '步数: ∞' : '限 $maxMoves 步',
      AppLanguage.zhHant => maxMoves == null ? '步數: ∞' : '限 $maxMoves 步',
      AppLanguage.ja => maxMoves == null ? '手数: ∞' : '$maxMoves 手以内',
      AppLanguage.ko => maxMoves == null ? '수 제한: ∞' : '$maxMoves수 이내',
    };

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: maxMoves != null ? const Color(0xFF5D3A1A) : Colors.black38,
        border: Border.all(
          color: maxMoves != null
              ? Colors.amberAccent
              : WoodenColors.goldBorder.withValues(alpha: 0.4),
          width: maxMoves != null ? 1.8 : 1.0,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (maxMoves != null)
              GestureDetector(
                onTap: () {
                  if (maxMoves! <= 1) {
                    onMaxMovesChanged(null);
                  } else {
                    onMaxMovesChanged(maxMoves! - 1);
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3),
                  child: Icon(
                    Icons.remove_circle_outline_rounded,
                    size: 17,
                    color: WoodenColors.textGoldCream,
                  ),
                ),
              ),
            GestureDetector(
              onTap: () => onMaxMovesChanged(maxMoves == null ? 5 : null),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  limitLabel,
                  style: const TextStyle(
                    color: WoodenColors.textGoldCream,
                    fontWeight: FontWeight.w900,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => onMaxMovesChanged((maxMoves ?? 0) + 1),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  Icons.add_circle_outline_rounded,
                  size: 17,
                  color: WoodenColors.textGoldCream,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
