import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class HomeLogoBanner extends StatelessWidget {
  final AppLanguage language;
  final AppStrings strings;

  const HomeLogoBanner({
    super.key,
    required this.language,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF8E1C1C).withValues(alpha: 0.55),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB71C1C).withValues(alpha: 0.4),
                blurRadius: 30,
                spreadRadius: 10,
              ),
            ],
          ),
        ),
        Column(
          children: [
            Text(
              strings.appTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFD54F),
                fontSize: 44,
                fontWeight: FontWeight.w900,
                fontFamily: 'serif',
                letterSpacing: 1.5,
                shadows: [
                  Shadow(
                    color: Color(0xFF2B1104),
                    offset: Offset(0, 4),
                    blurRadius: 4,
                  ),
                  Shadow(
                    color: Colors.black87,
                    offset: Offset(0, 8),
                    blurRadius: 12,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: WoodenColors.goldBorder.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                switch (language) {
                  AppLanguage.vi => 'KỲ NGHỆ ĐỈNH CAO',
                  AppLanguage.en => 'ART OF XIANGQI',
                  AppLanguage.zhHans => '楚河汉界 · 巅峰对弈',
                  AppLanguage.zhHant => '楚河漢界 · 巔峰對弈',
                  AppLanguage.ja => '楚河漢界 · 頂上対局',
                  AppLanguage.ko => '초하한계 · 정상 대국',
                },
                style: const TextStyle(
                  color: Color(0xFFFFECB3),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
