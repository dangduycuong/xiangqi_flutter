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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          WoodenCircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            size: 42,
            onPressed: onBack,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              strings.customBoardEditor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFFFECB3),
                fontSize: 19,
                fontWeight: FontWeight.w900,
                fontFamily: 'serif',
              ),
            ),
          ),
          if (isScanning)
            const SizedBox(
              key: ValueKey('scanning_loader'),
              width: 42,
              height: 42,
              child: Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFFFFECB3),
                ),
              ),
            )
          else
            WoodenCircleButton(
              key: const ValueKey('scan_button'),
              icon: Icons.document_scanner_rounded,
              tooltip: 'Quét từ ảnh',
              size: 42,
              onPressed: onScanBoard,
            ),
          const SizedBox(width: 8),
          WoodenCircleButton(
            icon: Icons.delete_sweep_rounded,
            tooltip: strings.clearBoard,
            size: 42,
            onPressed: onClearBoard,
          ),
          const SizedBox(width: 8),
          WoodenCircleButton(
            icon: Icons.grid_on_rounded,
            tooltip: strings.resetBoard,
            size: 42,
            onPressed: onResetBoard,
          ),
        ],
      ),
    );
  }
}
