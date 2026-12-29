import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class CapturedPiecesBar extends StatelessWidget {
  final GameState state;

  const CapturedPiecesBar({super.key, required this.state});

  int _sortWeight(Piece p) {
    if (p.isFaceDown) return 99;
    return switch (p.type) {
      PieceType.chariot => 1,
      PieceType.cannon => 2,
      PieceType.horse => 3,
      PieceType.elephant => 4,
      PieceType.advisor => 5,
      PieceType.soldier => 6,
      PieceType.general => 0,
    };
  }

  Widget _buildSideRow(Side side, List<Piece> pieces) {
    final sorted = [...pieces]
      ..sort((a, b) => _sortWeight(a).compareTo(_sortWeight(b)));

    final isRightAligned = side == Side.red;

    return Expanded(
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: WoodenColors.woodDark.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: WoodenColors.woodMid.withValues(alpha: 0.45),
          ),
        ),
        child: sorted.isEmpty
            ? Center(
                child: Text(
                  side == Side.red ? 'Đỏ mất: 0' : 'Đen mất: 0',
                  style: TextStyle(
                    color: Colors.amber.shade100.withValues(alpha: 0.55),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                reverse: isRightAligned,
                itemCount: sorted.length,
                separatorBuilder: (_, _) => const SizedBox(width: 4),
                itemBuilder: (_, idx) => Center(
                  child: PieceWidget(
                    piece: sorted[idx],
                    isSelected: false,
                    size: 30,
                  ),
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (state.activePuzzle != null) return const SizedBox.shrink();

    final redLost = state.capturedPieces
        .where((p) => p.side == Side.red)
        .toList();
    final blackLost = state.capturedPieces
        .where((p) => p.side == Side.black)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Row(
        children: [
          _buildSideRow(Side.black, blackLost),
          const SizedBox(width: 8),
          _buildSideRow(Side.red, redLost),
        ],
      ),
    );
  }
}
