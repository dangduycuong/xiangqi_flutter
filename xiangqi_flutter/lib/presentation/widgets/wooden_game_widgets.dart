import 'package:material_ui/material_ui.dart';

/// Bảng màu chuẩn phong cách Game Cờ Tướng Cổ Phong
class WoodenColors {
  static const Color bgDark = Color(0xFF3A2416);
  static const Color bgLight = Color(0xFF5A3921);
  static const Color panelCream = Color(0xFFF3E2C3);
  static const Color woodLight = Color(0xFFD9A76A);
  static const Color woodMid = Color(0xFFB57C43);
  static const Color woodDark = Color(0xFF6B4220);
  static const Color goldBorder = Color(0xFFE6B86A);
  static const Color textDarkBrown = Color(0xFF4A2508);
}

/// Nút bấm tròn dập nổi viền vàng đồng giống trong ảnh mẫu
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
                      highlightColor ?? const Color(0xFF43A047),
                      const Color(0xFF1B5E20),
                    ]
                  : const [WoodenColors.woodLight, WoodenColors.woodMid],
            ),
            border: Border.all(
              color: isHighlighted
                  ? Colors.amberAccent
                  : WoodenColors.goldBorder,
              width: 2.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF261409),
                offset: Offset(0, 3),
                blurRadius: 2,
              ),
              BoxShadow(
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
                color: WoodenColors.woodDark.withValues(alpha: 0.55),
                width: 1.2,
              ),
            ),
            child: Icon(
              icon,
              color: isHighlighted ? Colors.white : WoodenColors.textDarkBrown,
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

/// Thẻ bài lớn ở Màn hình Sảnh Chính (Chơi Với Máy, Hai Người Chơi, Kho Cờ Thế...)
class WoodenMenuBanner extends StatelessWidget {
  final String title;
  final String badgeText;
  final Color badgeColor;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const WoodenMenuBanner({
    super.key,
    required this.title,
    required this.badgeText,
    required this.badgeColor,
    required this.trailingIcon,
    required this.onTap,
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
              // Huy hiệu quân cờ tròn bên trái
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

/// Thẻ thông tin người chơi (Đỏ / Đen + Avatar Tướng + Đồng hồ) đặt trên và dưới bàn cờ
class PlayerBannerCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String generalChar;
  final Color generalColor;
  final bool isTurn;
  final String? clockText;
  final bool isAvatarOnLeft;

  const PlayerBannerCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.generalChar,
    required this.generalColor,
    required this.isTurn,
    this.clockText,
    this.isAvatarOnLeft = false,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFFF8E7), Color(0xFFD7B57E)],
        ),
        border: Border.all(
          color: isTurn ? Colors.amberAccent : generalColor,
          width: isTurn ? 3.0 : 2.0,
        ),
        boxShadow: isTurn
            ? [
                BoxShadow(
                  color: Colors.amberAccent.withValues(alpha: 0.65),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          generalChar,
          style: TextStyle(
            color: generalColor,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            fontFamily: 'serif',
          ),
        ),
      ),
    );

    final infoColumn = Expanded(
      child: Column(
        crossAxisAlignment: isAvatarOnLeft
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFFFECB3),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              clockText ?? subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isTurn ? Colors.amberAccent : Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [Color(0xFF9C6635), Color(0xFF754720)],
        ),
        border: Border.all(
          color: isTurn ? Colors.amberAccent : WoodenColors.goldBorder,
          width: isTurn ? 2.0 : 1.2,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black38, offset: Offset(0, 3), blurRadius: 4),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: isAvatarOnLeft
            ? [avatar, const SizedBox(width: 8), infoColumn]
            : [infoColumn, const SizedBox(width: 8), avatar],
      ),
    );
  }
}
