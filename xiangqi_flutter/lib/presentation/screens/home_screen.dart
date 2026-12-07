import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/board_editor_screen.dart';
import 'package:xiangqi_flutter/presentation/screens/game/game_screen.dart';
import 'package:xiangqi_flutter/presentation/widgets/about_game_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/puzzle_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openGameScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<GameBloc>(),
          child: const GameScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        final s = AppStrings(state.language);

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.1,
                colors: [WoodenColors.bgLight, WoodenColors.bgDark],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Hàng nút tròn góc trên (Âm thanh, Giới thiệu & Chọn 4 Ngôn ngữ)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            WoodenCircleButton(
                              icon: state.isSoundEnabled
                                  ? Icons.volume_up_rounded
                                  : Icons.volume_off_rounded,
                              onPressed: () => context.read<GameBloc>().add(
                                const SoundToggled(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            WoodenCircleButton(
                              icon: Icons.info_outline_rounded,
                              onPressed: () =>
                                  AboutGameDialog.show(context, state.language),
                            ),
                          ],
                        ),
                        PopupMenuButton<AppLanguage>(
                          color: const Color(0xFF3E2716),
                          onSelected: (lang) => context.read<GameBloc>().add(
                            LanguageChanged(lang),
                          ),
                          itemBuilder: (_) => AppLanguage.values
                              .map(
                                (lang) => PopupMenuItem(
                                  value: lang,
                                  child: Row(
                                    children: [
                                      Text(
                                        lang.flag,
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        lang.label,
                                        style: TextStyle(
                                          color: lang == state.language
                                              ? Colors.amberAccent
                                              : Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                colors: [
                                  WoodenColors.woodLight,
                                  WoodenColors.woodMid,
                                ],
                              ),
                              border: Border.all(
                                color: WoodenColors.goldBorder,
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black38,
                                  offset: Offset(0, 3),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Text(
                              '${state.language.flag} ${state.language.label}',
                              style: const TextStyle(
                                color: WoodenColors.textDarkBrown,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Biểu trưng Game Cờ Tướng thư pháp ở trung tâm
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF8E1C1C)
                              .withValues(alpha: 0.55),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFB71C1C)
                                  .withValues(alpha: 0.4),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            s.appTitle,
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: WoodenColors.goldBorder.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Text(
                              switch (state.language) {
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
                  ),

                  const Spacer(),
                  // 4 Thẻ chức năng lớn phong cách game cổ phong
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      children: [
                        WoodenMenuBanner(
                          title: s.vsAiMode,
                          badgeText: '將',
                          badgeColor: const Color(0xFF1E1E1E),
                          trailingIcon: Icons.smart_toy_rounded,
                          onTap: () async {
                            await NewGameDialog.show(
                              context,
                              state.copyWith(gameMode: GameMode.vsAi),
                              onStarted: () => _openGameScreen(context),
                            );
                          },
                        ),
                        WoodenMenuBanner(
                          title: s.twoPlayersMode,
                          badgeText: '帥',
                          badgeColor: const Color(0xFFB71C1C),
                          trailingIcon: Icons.people_alt_rounded,
                          onTap: () async {
                            await NewGameDialog.show(
                              context,
                              state.copyWith(gameMode: GameMode.twoPlayers),
                              onStarted: () => _openGameScreen(context),
                            );
                          },
                        ),
                        WoodenMenuBanner(
                          title: s.endgamePuzzles,
                          badgeText: '砲',
                          badgeColor: const Color(0xFFB71C1C),
                          trailingIcon: Icons.extension_rounded,
                          onTap: () {
                            PuzzleDialog.show(
                              context,
                              state.language,
                              onPuzzleSelected: () => _openGameScreen(context),
                            );
                          },
                        ),
                        WoodenMenuBanner(
                          title: s.customBoardEditor,
                          badgeText: '車',
                          badgeColor: const Color(0xFF1E1E1E),
                          trailingIcon: Icons.edit_note_rounded,
                          onTap: () {
                            final bloc = context.read<GameBloc>();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: bloc,
                                  child: BoardEditorScreen(
                                    language: state.language,
                                    onPlayStarted: () =>
                                        _openGameScreen(context),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
