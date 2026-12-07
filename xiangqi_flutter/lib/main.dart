import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/engine/pikafish_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/settings/settings_cubit.dart';
import 'package:xiangqi_flutter/presentation/screens/home/home_screen.dart';

void main() {
  runApp(const XiangqiApp());
}

class XiangqiApp extends StatelessWidget {
  const XiangqiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsCubit()),
        BlocProvider(create: (_) => GameBloc(engine: PikafishEngine())),
      ],
      child: MaterialApp(
        title: 'Cờ Tướng',
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          final clampedScale = mediaQuery.textScaler.scale(1.0).clamp(0.9, 1.1);
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: TextScaler.linear(clampedScale),
            ),
            child: child!,
          );
        },
        home: const HomeScreen(),
      ),
    );
  }
}
