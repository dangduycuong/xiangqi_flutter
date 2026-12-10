import 'package:material_ui/material_ui.dart';

/// Bảng màu chuẩn phong cách Game Cờ Tướng Cổ Phong (Single Source of Truth)
class WoodenColors {
  // Nền & Khung gỗ
  static const Color bgDark = Color(0xFF3A2416);
  static const Color bgLight = Color(0xFF5A3921);
  static const Color panelCream = Color(0xFFF3E2C3);
  static const Color panelInner = Color(0xFFE7D0A9);

  // Tông gỗ sáng & trung bình
  static const Color woodLight = Color(0xFFD9A76A);
  static const Color woodMid = Color(0xFFB57C43);
  static const Color woodDark = Color(0xFF6B4220);

  // Tông gỗ trầm (Dùng cho nút hành động chính & huy hiệu cổ phong)
  static const Color woodDeepTop = Color(0xFF6D3B18);
  static const Color woodDeepBottom = Color(0xFF3E1F0B);
  static const Color woodInkBg = Color(0xFF3D1C0A);

  // Viền & Điểm nhấn
  static const Color goldBorder = Color(0xFFE6B86A);
  static const Color crimson = Color(0xFFB71C1C);

  // Màu chữ
  static const Color textDarkBrown = Color(0xFF4A2508);
  static const Color textGoldCream = Color(0xFFFFECB3);

  // Bộ chuyển sắc (Gradients) dùng chung
  static const List<Color> primaryButtonGradient = [
    woodDeepTop,
    woodDeepBottom,
  ];
  static const List<Color> secondaryButtonGradient = [woodLight, woodMid];
}

/// Hệ thống kiểu chữ chuẩn toàn ứng dụng
class WoodenTextStyles {
  static const String displayFontFamily = 'serif';

  static const TextStyle dialogTitle = TextStyle(
    color: WoodenColors.textDarkBrown,
    fontSize: 21,
    fontWeight: FontWeight.w900,
    fontFamily: displayFontFamily,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: WoodenColors.textDarkBrown,
    fontSize: 14,
    fontWeight: FontWeight.w800,
  );

  static const TextStyle menuBannerTitle = TextStyle(
    color: WoodenColors.textGoldCream,
    fontSize: 18,
    fontWeight: FontWeight.w900,
    letterSpacing: 0.5,
  );

  static const TextStyle primaryButton = TextStyle(
    color: WoodenColors.textGoldCream,
    fontSize: 16,
    fontWeight: FontWeight.w900,
    letterSpacing: 0.8,
  );

  static const TextStyle secondaryButton = TextStyle(
    color: WoodenColors.textDarkBrown,
    fontSize: 13.5,
    fontWeight: FontWeight.w900,
  );
}
