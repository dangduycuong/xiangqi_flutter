import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class EditorPiecePalette extends StatelessWidget {
  final AppStrings strings;
  final Piece? selectedBrush;
  final ValueChanged<Piece?> onBrushSelected;
  final VoidCallback onSaveTap;
  final VoidCallback onPlayTap;

  const EditorPiecePalette({
    super.key,
    required this.strings,
    required this.selectedBrush,
    required this.onBrushSelected,
    required this.onSaveTap,
    required this.onPlayTap,
  });

  static const List<Piece> _redPalette = [
    Piece(side: Side.red, type: PieceType.general),
    Piece(side: Side.red, type: PieceType.advisor),
    Piece(side: Side.red, type: PieceType.elephant),
    Piece(side: Side.red, type: PieceType.horse),
    Piece(side: Side.red, type: PieceType.chariot),
    Piece(side: Side.red, type: PieceType.cannon),
    Piece(side: Side.red, type: PieceType.soldier),
  ];

  static const List<Piece> _blackPalette = [
    Piece(side: Side.black, type: PieceType.general),
    Piece(side: Side.black, type: PieceType.advisor),
    Piece(side: Side.black, type: PieceType.elephant),
    Piece(side: Side.black, type: PieceType.horse),
    Piece(side: Side.black, type: PieceType.chariot),
    Piece(side: Side.black, type: PieceType.cannon),
    Piece(side: Side.black, type: PieceType.soldier),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 2, 10, 10),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: WoodenColors.panelCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WoodenColors.woodMid, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemSize = ((constraints.maxWidth - 28) / 8).clamp(30.0, 40.0);
          return Column(
            children: [
              _buildPaletteRow(_redPalette, itemSize: itemSize),
              const SizedBox(height: 6),
              _buildPaletteRow(
                _blackPalette,
                itemSize: itemSize,
                includeEraser: true,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: WoodenActionButton(
                      icon: Icons.bookmark_add_rounded,
                      label: strings.savePuzzle,
                      variant: WoodenButtonVariant.secondary,
                      expand: true,
                      fontSize: 13.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      onTap: onSaveTap,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: WoodenActionButton(
                      icon: Icons.play_arrow_rounded,
                      label: strings.playNow,
                      variant: WoodenButtonVariant.primary,
                      expand: true,
                      fontSize: 13.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      onTap: onPlayTap,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaletteRow(
    List<Piece> pieces, {
    required double itemSize,
    bool includeEraser = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ...pieces.map((p) {
          final isSelected =
              selectedBrush != null &&
              selectedBrush!.side == p.side &&
              selectedBrush!.type == p.type;
          return GestureDetector(
            onTap: () => onBrushSelected(p),
            child: PieceWidget(
              piece: p,
              isSelected: isSelected,
              size: itemSize,
            ),
          );
        }),
        if (includeEraser)
          GestureDetector(
            onTap: () => onBrushSelected(null),
            child: Container(
              width: itemSize,
              height: itemSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selectedBrush == null
                    ? WoodenColors.crimson
                    : WoodenColors.woodDark.withValues(alpha: 0.25),
                border: Border.all(
                  color: selectedBrush == null
                      ? Colors.amberAccent
                      : WoodenColors.woodDark,
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.cleaning_services_rounded,
                color: selectedBrush == null
                    ? Colors.white
                    : WoodenColors.textDarkBrown,
                size: itemSize * 0.48,
              ),
            ),
          )
        else
          SizedBox(width: itemSize, height: itemSize),
      ],
    );
  }
}
