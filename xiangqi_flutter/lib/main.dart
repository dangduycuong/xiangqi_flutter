import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/engine/pikafish_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/screens/game_screen.dart';

void main() {
  runApp(const XiangqiApp());
}

class XiangqiApp extends StatelessWidget {
  const XiangqiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cờ Tướng Offline',
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (_) => GameBloc(engine: PikafishEngine()),
        child: const GameScreen(),
      ),
    );
  }
}
