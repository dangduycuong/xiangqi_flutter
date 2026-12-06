import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class AboutGameDialog extends StatelessWidget {
  final AppLanguage language;

  const AboutGameDialog({super.key, required this.language});

  static Future<void> show(BuildContext context, AppLanguage language) {
    return showDialog(
      context: context,
      builder: (_) => AboutGameDialog(language: language),
    );
  }

  Future<void> _openGithubRepo() async {
    final uri = Uri.parse('https://github.com/dangduycuong/xiangqi_flutter');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(language);

    final titleText = switch (language) {
      AppLanguage.vi => 'Giới Thiệu & Bản Quyền',
      AppLanguage.en => 'About & Open Source License',
      AppLanguage.zhHans => '关于与开源许可',
      AppLanguage.zhHant => '關於與開源許可',
      AppLanguage.ja => 'アプリについて・ライセンス',
      AppLanguage.ko => '앱 정보 및 오픈소스 라이선스',
    };

    final descText = switch (language) {
      AppLanguage.vi => 'Trò chơi Cờ Tướng cổ điển với giao diện gỗ tinh giản, hỗ trợ đấu trí nhiều cấp độ, cờ thế giang hồ và chế độ 2 người chơi đối diện.',
      AppLanguage.en => 'A clean, traditional Xiangqi game featuring multi-level AI, classic endgame puzzles, custom board editor, and 2-player pass-and-play.',
      AppLanguage.zhHans => '简约古风中国象棋，支持多级人机对弈、经典残局闯关、自定义摆棋及双面对弈模式。',
      AppLanguage.zhHant => '簡約古風中國象棋，支持多級人機對弈、經典殘局闖關、自定義擺棋及雙面對弈模式。',
      AppLanguage.ja =>
        '洗練された木目調の伝統的な中国象棋（シャンチー）ゲーム。多段階のAI対局、詰将棋（残局）、盤面編集、2人対局モードを搭載。',
      AppLanguage.ko => '깔끔한 전통 원목 스타일의 샹치(중국장기) 게임입니다. 다양한 난이도의 AI 대국, 고전 묘수풀이, 기물 배치, 2인 대국 모드를 지원합니다.',
    };

    final engineNotice = switch (language) {
      AppLanguage.vi => 'Bộ máy tính toán AI sử dụng mã nguồn mở Pikafish (phát triển từ Stockfish), phát hành theo Giấy phép Công cộng GNU v3.0 (GPL-3.0).',
      AppLanguage.en => 'The AI engine is powered by Pikafish (derived from Stockfish), licensed under the GNU General Public License v3.0 (GPL-3.0).',
      AppLanguage.zhHans =>
        '象棋引擎采用开源项目 Pikafish（基于 Stockfish），遵循 GNU 通用公共许可证 v3.0 (GPL-3.0) 发布。',
      AppLanguage.zhHant =>
        '象棋引擎採用開源項目 Pikafish（基於 Stockfish），遵循 GNU 通用公共許可證 v3.0 (GPL-3.0) 發布。',
      AppLanguage.ja => '思考エンジンには Stockfish 派生のオープンソース「Pikafish」を使用しており、GNU 一般公衆利用許諾書 v3.0 (GPL-3.0) に基づき公開されています。',
      AppLanguage.ko => 'AI 엔진은 Stockfish 기반 오픈소스인 Pikafish를 사용하며, GNU 일반 공중 사용 허가서 v3.0 (GPL-3.0)에 따라 배포됩니다.',
    };

    final licenseBtnText = switch (language) {
      AppLanguage.vi => 'Xem giấy phép GPL-3.0',
      AppLanguage.en => 'View GPL-3.0 License',
      AppLanguage.zhHans => '查看开源许可证',
      AppLanguage.zhHant => '查看開源許可證',
      AppLanguage.ja => 'GPL-3.0 ライセンスを表示',
      AppLanguage.ko => 'GPL-3.0 라이선스 보기',
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                color: WoodenColors.panelCream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: WoodenColors.woodMid, width: 5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black87,
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    titleText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: WoodenColors.textDarkBrown,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'serif',
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'v1.0.0',
                    style: TextStyle(
                      color: WoodenColors.woodDark,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(color: WoodenColors.woodMid, height: 24),
                  Text(
                    descText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: WoodenColors.textDarkBrown,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7D0A9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: WoodenColors.woodMid.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          engineNotice,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: WoodenColors.textDarkBrown,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: _openGithubRepo,
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.open_in_new_rounded,
                                  size: 15,
                                  color: Color(0xFF8E1C1C),
                                ),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'https://github.com/dangduycuong/xiangqi_flutter',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF8E1C1C),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Color(0xFF8E1C1C),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: WoodenColors.woodDark,
                      foregroundColor: const Color(0xFFFFECB3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () {
                      showLicensePage(
                        context: context,
                        applicationName: s.appTitle,
                        applicationVersion: '1.0.0',
                        applicationLegalese: 'Xiangqi Engine: Pikafish (Copyright © Stockfish & Pikafish developers) - Licensed under GNU GPL v3.0.',
                      );
                    },
                    icon: const Icon(Icons.description_outlined, size: 18),
                    label: Text(
                      licenseBtnText,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -12,
              right: -10,
              child: WoodenCircleButton(
                icon: Icons.close_rounded,
                size: 40,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
