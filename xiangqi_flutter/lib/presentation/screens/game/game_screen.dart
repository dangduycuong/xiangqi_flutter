import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/bloc/settings/settings_cubit.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/captured_pieces_bar.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/game_action_bar.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/game_board_container.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/game_evaluation_history_bar.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/game_players_header.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/game_status_banner.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.select(
      (SettingsCubit cubit) => cubit.state.language,
    );
    final s = AppStrings(language);

    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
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
                  GamePlayersHeader(state: state, strings: s),
                  GameStatusBanner(
                    state: state,
                    strings: s,
                    language: language,
                  ),
                  GameEvaluationHistoryBar(state: state, language: language),
                  CapturedPiecesBar(state: state),
                  GameBoardContainer(state: state),
                  GameActionBar(state: state, language: language, strings: s),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
