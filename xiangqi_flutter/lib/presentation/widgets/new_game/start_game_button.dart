import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class StartGameButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const StartGameButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return WoodenActionButton(
      label: label,
      icon: Icons.play_arrow_rounded,
      expand: true,
      fontSize: 17,
      padding: const EdgeInsets.symmetric(vertical: 12),
      onTap: onTap,
    );
  }
}
