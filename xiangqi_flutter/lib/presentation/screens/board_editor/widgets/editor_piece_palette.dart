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
      child: Column(
        children: [
          _buildPaletteRow(_redPalette),
          const SizedBox(height: 6),
          _buildPaletteRow(_blackPalette, includeEraser: true),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              WoodenActionButton(
                icon: Icons.bookmark_add_rounded,
                label: strings.savePuzzle,
                variant: WoodenButtonVariant.secondary,
                fontSize: 13.5,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                onTap: onSaveTap,
              ),
              WoodenActionButton(
                icon: Icons.play_arrow_rounded,
                label: strings.playNow,
                variant: WoodenButtonVariant.primary,
                fontSize: 13.5,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                onTap: onPlayTap,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaletteRow(List<Piece> pieces, {bool includeEraser = false}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ...pieces.map((p) {
            final isSelected =
                selectedBrush != null &&
                selectedBrush!.side == p.side &&
                selectedBrush!.type == p.type;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => onBrushSelected(p),
                child: PieceWidget(piece: p, isSelected: isSelected, size: 38),
              ),
            );
          }),
          if (includeEraser)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: GestureDetector(
                onTap: () => onBrushSelected(null),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selectedBrush == null
                        ? const Color(0xFFB71C1C)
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
                    size: 18,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWoodenActionBtn({
    required IconData icon,
    required String label,
    required List<Color> colors,
    required Color textColor,
    Color borderColor = WoodenColors.woodDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          border: Border.all(color: borderColor, width: 1.8),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              offset: Offset(0, 3),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: textColor, size: 19),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
