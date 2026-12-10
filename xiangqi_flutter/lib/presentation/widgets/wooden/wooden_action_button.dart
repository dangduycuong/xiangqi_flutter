import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden/wooden_colors.dart';

enum WoodenButtonVariant {
  /// Gỗ trầm (#6D3B18 -> #3E1F0B), viền vàng kim, chữ ánh ngà
  primary,

  /// Gỗ sáng (#D9A76A -> #B57C43), viền nâu sẫm, chữ nâu đậm
  secondary,
}

class WoodenActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final WoodenButtonVariant variant;
  final bool expand;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  const WoodenActionButton({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
    this.variant = WoodenButtonVariant.primary,
    this.expand = false,
    this.fontSize = 15,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == WoodenButtonVariant.primary;
    final colors = isPrimary
        ? WoodenColors.primaryButtonGradient
        : WoodenColors.secondaryButtonGradient;
    final borderColor = isPrimary
        ? WoodenColors.goldBorder
        : WoodenColors.woodDark;
    final contentColor = isPrimary
        ? WoodenColors.textGoldCream
        : WoodenColors.textDarkBrown;

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: contentColor, size: fontSize + 5),
          const SizedBox(width: 6),
        ],
        Text(
          label,
          style: TextStyle(
            color: contentColor,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: isPrimary ? 0.6 : 0.2,
          ),
        ),
      ],
    );

    return Opacity(
      opacity: onTap != null ? 1.0 : 0.5,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: expand ? double.infinity : null,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
            border: Border.all(
              color: borderColor,
              width: isPrimary ? 2.0 : 1.8,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                offset: Offset(0, 3),
                blurRadius: 5,
              ),
            ],
          ),
          child: content,
        ),
      ),
    );
  }
}
