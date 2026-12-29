import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_language.dart';
import 'package:xiangqi_flutter/core/utils/mystery_board_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class CustomizeRevealedPieceDialog extends StatelessWidget {
  final Piece currentPiece;
  final int currentPieceIndex;
  final List<Piece?> board;
  final List<Piece> capturedPieces;
  final AppLanguage language;

  const CustomizeRevealedPieceDialog({
    super.key,
    required this.currentPiece,
    required this.currentPieceIndex,
    required this.board,
    required this.capturedPieces,
    required this.language,
  });

  static Future<PieceType?> show(
    BuildContext context, {
    required Piece currentPiece,
    required int currentPieceIndex,
    required List<Piece?> board,
    required List<Piece> capturedPieces,
    required AppLanguage language,
  }) {
    return showDialog<PieceType>(
      context: context,
      builder: (_) => CustomizeRevealedPieceDialog(
        currentPiece: currentPiece,
        currentPieceIndex: currentPieceIndex,
        board: board,
        capturedPieces: capturedPieces,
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
    return WoodenDialogShell(
      maxWidth: 340,
      borderWidth: 4,
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _title,
            style: WoodenTextStyles.dialogTitle.copyWith(fontSize: 18),
          ),
          const Divider(color: WoodenColors.woodMid, height: 20),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: MysteryBoardHelper.customizableTypes.map((type) {
              final isCurrent = currentPiece.type == type;
              final maxCount = MysteryBoardHelper.maxCountForType(type);
              final knownCount = MysteryBoardHelper.countKnownRevealedPieces(
                board: board,
                capturedPieces: capturedPieces,
                side: currentPiece.side,
                type: type,
                ignoreBoardIndex: currentPieceIndex,
              );
              final isEnabled = isCurrent || knownCount < maxCount;

              return Opacity(
                opacity: isEnabled ? 1.0 : 0.38,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: isEnabled ? () => Navigator.pop(context, type) : null,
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
                            ? WoodenColors.crimson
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
                          '${_pieceLabel(type)} ($knownCount/$maxCount)',
                          style: const TextStyle(
                            color: WoodenColors.textDarkBrown,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
