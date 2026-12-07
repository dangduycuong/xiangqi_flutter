import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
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
                  HomeTopBar(
                    language: state.language,
                    isSoundEnabled: state.isSoundEnabled,
                  ),
                  const Spacer(),
                  HomeLogoBanner(language: state.language, strings: s),
                  const Spacer(),
                  HomeMenuList(
                    state: state,
                    strings: s,
                    onOpenGameScreen: () => _openGameScreen(context),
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
