import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden/wooden_colors.dart';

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
