import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

enum GameStatus { playing, check, redWon, blackWon }

class GameState extends Equatable {
  final List<Piece?> board;
  final Side currentTurn;
  final int? selectedIndex;
  final List<int> validMoves;
  final Move? lastMove;
  final GameStatus status;
  final List<String> fenHistory;

  const GameState({
    required this.board,
    required this.currentTurn,
    this.selectedIndex,
    this.validMoves = const [],
    this.lastMove,
    this.status = GameStatus.playing,
    this.fenHistory = const [],
  });

  factory GameState.initial() {
    const initialFen = BoardConstants.initialFen;
    return GameState(
      board: FenHelper.fenToBoard(initialFen),
      currentTurn: Side.red,
      fenHistory: const [initialFen],
    );
  }

  GameState copyWith({
    List<Piece?>? board,
    Side? currentTurn,
    int? Function()? selectedIndex,
    List<int>? validMoves,
    Move? Function()? lastMove,
    GameStatus? status,
    List<String>? fenHistory,
  }) {
    return GameState(
      board: board ?? this.board,
      currentTurn: currentTurn ?? this.currentTurn,
      selectedIndex: selectedIndex != null
          ? selectedIndex()
          : this.selectedIndex,
      validMoves: validMoves ?? this.validMoves,
      lastMove: lastMove != null ? lastMove() : this.lastMove,
      status: status ?? this.status,
      fenHistory: fenHistory ?? this.fenHistory,
    );
  }

  @override
  List<Object?> get props => [
    board,
    currentTurn,
    selectedIndex,
    validMoves,
    lastMove,
    status,
    fenHistory,
  ];
}
