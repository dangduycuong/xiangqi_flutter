import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden/wooden_colors.dart';

/// Nút bấm tròn dập nổi viền vàng đồng
class WoodenCircleButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final double size;
  final bool isHighlighted;
  final Color? highlightColor;

  const WoodenCircleButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.size = 48,
    this.isHighlighted = false,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    final button = GestureDetector(
      onTap: onPressed,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isHighlighted
                  ? [
                      highlightColor ?? const Color(0xFF5D371B),
                      const Color(0xFF3A200E),
                    ]
                  : const [WoodenColors.woodLight, WoodenColors.woodMid],
            ),
            border: Border.all(
              color: isHighlighted
                  ? const Color(0xFFFFD54F)
                  : WoodenColors.goldBorder,
              width: isHighlighted ? 2.4 : 2.2,
            ),
            boxShadow: [
              if (isHighlighted)
                BoxShadow(
                  color: const Color(0xFFFFD54F).withValues(alpha: 0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              const BoxShadow(
                color: Color(0xFF261409),
                offset: Offset(0, 3),
                blurRadius: 2,
              ),
              const BoxShadow(
                color: Colors.black38,
                offset: Offset(0, 5),
                blurRadius: 6,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isHighlighted
                    ? const Color(0xFFFFD54F).withValues(alpha: 0.45)
                    : WoodenColors.woodDark.withValues(alpha: 0.55),
                width: 1.2,
              ),
            ),
            child: Icon(
              icon,
              color: isHighlighted
                  ? WoodenColors.textGoldCream
                  : WoodenColors.textDarkBrown,
              size: size * 0.48,
            ),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
