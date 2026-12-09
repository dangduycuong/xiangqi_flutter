import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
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
  final bool? isMysteryMode;
  final AiDifficulty? difficulty;
  final Side? playerSide;
  final bool? isPlayerFirst;
  final TimeLimit? timeLimit;

  const GameStarted({
    this.gameMode,
    this.isMysteryMode,
    this.difficulty,
    this.playerSide,
    this.isPlayerFirst,
    this.timeLimit,
  });

  @override
  List<Object?> get props => [
    gameMode,
    isMysteryMode,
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

/// Sự kiện cho phép người chơi đổi loại quân của một quân cờ đã lật trong chế độ Cờ Úp
class RevealedPieceChanged extends GameEvent {
  final int index;
  final PieceType newType;

  const RevealedPieceChanged({required this.index, required this.newType});

  @override
  List<Object?> get props => [index, newType];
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

class ForceAiMoveToggled extends GameEvent {
  const ForceAiMoveToggled();
}

/// Sự kiện đếm ngược đồng hồ mỗi giây
class TimerTicked extends GameEvent {
  const TimerTicked();
}

class PuzzleStarted extends GameEvent {
  final XiangqiPuzzle puzzle;
  const PuzzleStarted(this.puzzle);

  @override
  List<Object?> get props => [puzzle];
}
