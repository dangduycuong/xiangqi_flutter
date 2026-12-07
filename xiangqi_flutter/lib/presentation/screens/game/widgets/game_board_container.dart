import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_view.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class GameBoardContainer extends StatelessWidget {
  final GameState state;

  const GameBoardContainer({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFF5D3A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: WoodenColors.goldBorder, width: 2.2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: BoardView(state: state),
          ),
        ),
      ),
    );
  }
}
