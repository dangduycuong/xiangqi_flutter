import 'package:equatable/equatable.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

/// Khởi tạo hoặc chơi lại ván mới
class GameStarted extends GameEvent {
  const GameStarted();
}

/// Người chơi chạm vào một ô trên bàn cờ (0..89)
class SquareTapped extends GameEvent {
  final int index;

  const SquareTapped(this.index);

  @override
  List<Object?> get props => [index];
}

/// Yêu cầu đi lại nước trước đó (Undo)
class UndoRequested extends GameEvent {
  const UndoRequested();
}
