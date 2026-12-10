import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden/wooden_colors.dart';

/// Thẻ bài lớn ở Màn hình Sảnh Chính
class WoodenMenuBanner extends StatelessWidget {
  final String title;
  final String badgeText;
  final Color badgeColor;
  final IconData trailingIcon;
  final VoidCallback onTap;
  final Widget? customBadge;

  const WoodenMenuBanner({
    super.key,
    required this.title,
    this.badgeText = '',
    this.badgeColor = const Color(0xFFB71C1C),
    required this.trailingIcon,
    required this.onTap,
    this.customBadge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 68,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [WoodenColors.woodLight, WoodenColors.woodMid],
          ),
          border: Border.all(color: WoodenColors.goldBorder, width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFF241208),
              offset: Offset(0, 4),
              blurRadius: 2,
            ),
            BoxShadow(
              color: Colors.black45,
              offset: Offset(0, 8),
              blurRadius: 10,
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: WoodenColors.woodDark.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // Huy hiệu tròn bên trái
              if (customBadge != null)
                SizedBox(width: 48, height: 48, child: customBadge!)
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFFF8E7), Color(0xFFD7B57E)],
                    ),
                    border: Border.all(color: badgeColor, width: 2.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        offset: Offset(0, 2),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'serif',
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              // Dải mực tàu nền chữ tiêu đề
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D1C0A).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: WoodenColors.goldBorder.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFFFECB3),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(trailingIcon, color: WoodenColors.textDarkBrown, size: 24),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
