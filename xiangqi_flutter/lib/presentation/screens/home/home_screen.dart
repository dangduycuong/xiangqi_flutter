import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/bloc/settings/settings_cubit.dart';
import 'package:xiangqi_flutter/presentation/bloc/settings/settings_state.dart';
import 'package:xiangqi_flutter/presentation/screens/game/game_screen.dart';
import 'package:xiangqi_flutter/presentation/screens/home/widgets/home_logo_banner.dart';
import 'package:xiangqi_flutter/presentation/screens/home/widgets/home_menu_list.dart';
import 'package:xiangqi_flutter/presentation/screens/home/widgets/home_top_bar.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openGameScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        final s = AppStrings(settings.language);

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
                  HomeTopBar(
                    language: settings.language,
                    isSoundEnabled: settings.isSoundEnabled,
                  ),
                  const Spacer(),
                  HomeLogoBanner(language: settings.language, strings: s),
                  const Spacer(),
                  BlocBuilder<GameBloc, GameState>(
                    builder: (context, gameState) {
                      return HomeMenuList(
                        state: gameState,
                        language: settings.language,
                        strings: s,
                        onOpenGameScreen: () => _openGameScreen(context),
                      );
                    },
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
