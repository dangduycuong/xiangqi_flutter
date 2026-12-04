import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

class GameStarted extends GameEvent {
  final AiDifficulty? difficulty;
  final Side? playerSide;
  final bool? isPlayerFirst;

  const GameStarted({this.difficulty, this.playerSide, this.isPlayerFirst});

  @override
  List<Object?> get props => [difficulty, playerSide, isPlayerFirst];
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

/// Bật/tắt chế độ ép máy đi nước theo ý người dùng
class ForceAiMoveToggled extends GameEvent {
  const ForceAiMoveToggled();
}
