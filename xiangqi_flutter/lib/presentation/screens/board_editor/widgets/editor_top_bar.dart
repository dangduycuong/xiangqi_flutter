import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class EditorTopBar extends StatelessWidget {
  final AppStrings strings;
  final bool isScanning;
  final VoidCallback onBack;
  final VoidCallback onScanBoard;
  final VoidCallback onClearBoard;
  final VoidCallback onResetBoard;

  const EditorTopBar({
    super.key,
    required this.strings,
    required this.isScanning,
    required this.onBack,
    required this.onScanBoard,
    required this.onClearBoard,
    required this.onResetBoard,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          WoodenCircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            size: 40,
            onPressed: onBack,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                strings.customBoardEditor,
                style: const TextStyle(
                  color: WoodenColors.textGoldCream,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'serif',
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (isScanning)
            const SizedBox(
              key: ValueKey('scanning_loader'),
              width: 40,
              height: 40,
              child: Padding(
                padding: EdgeInsets.all(9),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: WoodenColors.textGoldCream,
                ),
              ),
            )
          else
            WoodenCircleButton(
              key: const ValueKey('scan_button'),
              icon: Icons.document_scanner_rounded,
              tooltip: 'Quét từ ảnh',
              size: 40,
              onPressed: onScanBoard,
            ),
          const SizedBox(width: 6),
          WoodenCircleButton(
            icon: Icons.delete_sweep_rounded,
            tooltip: strings.clearBoard,
            size: 40,
            onPressed: onClearBoard,
          ),
          const SizedBox(width: 6),
          WoodenCircleButton(
            icon: Icons.grid_on_rounded,
            tooltip: strings.resetBoard,
            size: 40,
            onPressed: onResetBoard,
          ),
        ],
      ),
    );
  }
}
