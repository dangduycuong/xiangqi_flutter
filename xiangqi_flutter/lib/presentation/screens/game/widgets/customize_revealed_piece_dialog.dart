import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_language.dart';
import 'package:xiangqi_flutter/core/utils/mystery_board_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class CustomizeRevealedPieceDialog extends StatelessWidget {
  final Piece currentPiece;
  final AppLanguage language;

  const CustomizeRevealedPieceDialog({
    super.key,
    required this.currentPiece,
    required this.language,
  });

  static Future<PieceType?> show(
    BuildContext context, {
    required Piece currentPiece,
    required AppLanguage language,
  }) {
    return showDialog<PieceType>(
      context: context,
      builder: (_) => CustomizeRevealedPieceDialog(
        currentPiece: currentPiece,
        language: language,
      ),
    );
  }

  String get _title => switch (language) {
    AppLanguage.vi => 'Đổi Quân Đã Lật',
    AppLanguage.zhHans => '自定义已翻棋子',
    AppLanguage.zhHant => '自訂已翻棋子',
    AppLanguage.ja => 'めくった駒を変更',
    AppLanguage.ko => '뒤집힌 기물 변경',
    AppLanguage.en => 'Change Revealed Piece',
  };

  String _pieceLabel(PieceType type) {
    if (language == AppLanguage.vi) {
      return switch (type) {
        PieceType.chariot => 'Xe',
        PieceType.cannon => 'Pháo',
        PieceType.horse => 'Mã',
        PieceType.elephant => 'Tượng',
        PieceType.advisor => 'Sĩ',
        PieceType.soldier => 'Tốt',
        PieceType.general => 'Tướng',
      };
    }
    return switch (type) {
      PieceType.chariot => 'Chariot',
      PieceType.cannon => 'Cannon',
      PieceType.horse => 'Horse',
      PieceType.elephant => 'Elephant',
      PieceType.advisor => 'Advisor',
      PieceType.soldier => 'Soldier',
      PieceType.general => 'General',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: WoodenColors.panelCream,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: WoodenColors.woodMid, width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _title,
                style: const TextStyle(
                  color: WoodenColors.textDarkBrown,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Divider(color: WoodenColors.woodMid, height: 20),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: MysteryBoardHelper.customizableTypes.map((type) {
                  final isCurrent = currentPiece.type == type;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(context, type),
                    child: Container(
                      width: 82,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? WoodenColors.woodMid.withValues(alpha: 0.25)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCurrent
                              ? const Color(0xFFB71C1C)
                              : WoodenColors.woodMid.withValues(alpha: 0.4),
                          width: isCurrent ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          PieceWidget(
                            piece: Piece(side: currentPiece.side, type: type),
                            isSelected: false,
                            size: 42,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _pieceLabel(type),
                            style: const TextStyle(
                              color: WoodenColors.textDarkBrown,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
