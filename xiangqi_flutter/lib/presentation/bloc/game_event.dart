import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

class GameStarted extends GameEvent {
  final AiDifficulty? difficulty;
  const GameStarted({this.difficulty});

  @override
  List<Object?> get props => [difficulty];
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
