import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

class GameStarted extends GameEvent {
  final GameMode? gameMode;
  final AiDifficulty? difficulty;
  final Side? playerSide;
  final bool? isPlayerFirst;
  final TimeLimit? timeLimit;

  const GameStarted({
    this.gameMode,
    this.difficulty,
    this.playerSide,
    this.isPlayerFirst,
    this.timeLimit,
  });

  @override
  List<Object?> get props => [
    gameMode,
    difficulty,
    playerSide,
    isPlayerFirst,
    timeLimit,
  ];
}

class PlayerSideChanged extends GameEvent {
  final Side playerSide;
  const PlayerSideChanged(this.playerSide);

  @override
  List<Object?> get props => [playerSide];
}

class SquareTapped extends GameEvent {
  final int index;
  const SquareTapped(this.index);

  @override
  List<Object?> get props => [index];
}

class UndoRequested extends GameEvent {
  const UndoRequested();
}

class DifficultyChanged extends GameEvent {
  final AiDifficulty difficulty;
  const DifficultyChanged(this.difficulty);

  @override
  List<Object?> get props => [difficulty];
}

class HintRequested extends GameEvent {
  const HintRequested();
}

class BoardFlipped extends GameEvent {
  const BoardFlipped();
}

class SoundToggled extends GameEvent {
  const SoundToggled();
}

class ForceAiMoveToggled extends GameEvent {
  const ForceAiMoveToggled();
}

/// Sự kiện đếm ngược đồng hồ mỗi giây
class TimerTicked extends GameEvent {
  const TimerTicked();
}

class LanguageChanged extends GameEvent {
  final AppLanguage language;
  const LanguageChanged(this.language);

  @override
  List<Object?> get props => [language];
}

class PuzzleStarted extends GameEvent {
  final XiangqiPuzzle puzzle;
  const PuzzleStarted(this.puzzle);

  @override
  List<Object?> get props => [puzzle];
}
