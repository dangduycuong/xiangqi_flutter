import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden/wooden_circle_button.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden/wooden_colors.dart';

/// Khung hộp thoại gỗ cổ phong dùng chung cho toàn bộ ứng dụng
class WoodenDialogShell extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final double? maxHeight;
  final EdgeInsetsGeometry padding;
  final EdgeInsets insetPadding;
  final double borderWidth;
  final VoidCallback? onClose;

  const WoodenDialogShell({
    super.key,
    required this.child,
    this.maxWidth = 420,
    this.maxHeight,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 20),
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 24,
    ),
    this.borderWidth = 5,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: insetPadding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight ?? double.infinity,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: padding,
              decoration: BoxDecoration(
                color: WoodenColors.panelCream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: WoodenColors.woodMid,
                  width: borderWidth,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black87,
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: child,
            ),
            Positioned(
              top: -12,
              right: -10,
              child: WoodenCircleButton(
                icon: Icons.close_rounded,
                size: 40,
                onPressed: onClose ?? () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
