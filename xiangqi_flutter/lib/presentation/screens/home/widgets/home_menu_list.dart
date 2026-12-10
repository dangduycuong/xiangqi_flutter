import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/board_editor_screen.dart';
import 'package:xiangqi_flutter/presentation/screens/home/widgets/home_menu_badges.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game/new_game_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/puzzle_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class HomeMenuList extends StatelessWidget {
  final GameState state;
  final AppLanguage language;
  final AppStrings strings;
  final VoidCallback onOpenGameScreen;

  const HomeMenuList({
    super.key,
    required this.state,
    required this.language,
    required this.strings,
    required this.onOpenGameScreen,
  });

  String get _aiScannerTitle {
    switch (language) {
      case AppLanguage.vi:
        return 'Quét Ảnh AI';
      case AppLanguage.zhHans:
        return 'AI 识谱';
      case AppLanguage.zhHant:
        return 'AI 識譜';
      case AppLanguage.ja:
        return 'AI 盤面認識';
      case AppLanguage.ko:
        return 'AI 기보 스캔';
      case AppLanguage.en:
        return 'AI Scanner';
    }
  }

  String get _standardXiangqiTitle {
    switch (language) {
      case AppLanguage.vi:
        return 'Cờ Tướng';
      case AppLanguage.zhHans:
        return '象棋';
      case AppLanguage.zhHant:
        return '象棋';
      case AppLanguage.ja:
        return 'シャンチー';
      case AppLanguage.ko:
        return '장기';
      case AppLanguage.en:
        return 'Xiangqi';
    }
  }

  String get _mysteryXiangqiTitle {
    switch (language) {
      case AppLanguage.vi:
        return 'Cờ Úp';
      case AppLanguage.zhHans:
        return '揭棋';
      case AppLanguage.zhHant:
        return '揭棋';
      case AppLanguage.ja:
        return '暗棋';
      case AppLanguage.ko:
        return '암기';
      case AppLanguage.en:
        return 'Mystery Chess';
    }
  }

  String get _endgamePuzzleTitle {
    switch (language) {
      case AppLanguage.vi:
        return 'Cờ Thế';
      case AppLanguage.zhHans:
        return '残局';
      case AppLanguage.zhHant:
        return '殘局';
      case AppLanguage.ja:
        return '詰将棋';
      case AppLanguage.ko:
        return '묘수풀이';
      case AppLanguage.en:
        return 'Puzzles';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        children: [
          WoodenMenuBanner(
            title: _aiScannerTitle,
            customBadge: const GeminiAiBadge(),
            trailingIcon: Icons.document_scanner_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BoardEditorScreen(
                    language: language,
                    onPlayStarted: onOpenGameScreen,
                    autoOpenScanner: true,
                  ),
                ),
              );
            },
          ),
          WoodenMenuBanner(
            title: _standardXiangqiTitle,
            customBadge: const AncientGeneralBadge(),
            trailingIcon: Icons.grid_on_rounded,
            onTap: () async {
              await NewGameDialog.show(
                context,
                state.copyWith(isMysteryMode: false),
                language: language,
                forcedMysteryMode: false,
                onStarted: onOpenGameScreen,
              );
            },
          ),
          WoodenMenuBanner(
            title: _mysteryXiangqiTitle,
            customBadge: const FaceDownPieceBadge(),
            trailingIcon: Icons.visibility_off_rounded,
            onTap: () async {
              await NewGameDialog.show(
                context,
                state.copyWith(isMysteryMode: true),
                language: language,
                forcedMysteryMode: true,
                onStarted: onOpenGameScreen,
              );
            },
          ),
          WoodenMenuBanner(
            title: _endgamePuzzleTitle,
            customBadge: const MiniPuzzleBoardBadge(),
            trailingIcon: Icons.extension_rounded,
            onTap: () {
              PuzzleDialog.show(
                context,
                language,
                onPuzzleSelected: onOpenGameScreen,
              );
            },
          ),
        ],
      ),
    );
  }
}
