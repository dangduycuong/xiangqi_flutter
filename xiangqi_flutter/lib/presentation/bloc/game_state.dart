import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

enum GameStatus { playing, check, redWon, blackWon }

class GameState extends Equatable {
  final List<Piece?> board;
  final Side currentTurn;
  final Side playerSide;
  final int? selectedIndex;
  final List<int> validMoves;
  final Move? lastMove;
  final Move? hintMove;
  final GameStatus status;
  final List<String> fenHistory;
  final bool isAiThinking;
  final AiDifficulty difficulty;
  final bool isBoardFlipped;
  final bool isSoundEnabled;

  const GameState({
    required this.board,
    required this.currentTurn,
    this.playerSide = Side.red,
    this.selectedIndex,
    this.validMoves = const [],
    this.lastMove,
    this.hintMove,
    this.status = GameStatus.playing,
    this.fenHistory = const [],
    this.isAiThinking = false,
    this.difficulty = AiDifficulty.medium,
    this.isBoardFlipped = false,
    this.isSoundEnabled = true,
  });

  factory GameState.initial({
    AiDifficulty difficulty = AiDifficulty.medium,
    Side playerSide = Side.red,
    bool isBoardFlipped = false,
    bool isSoundEnabled = true,
  }) {
    const initialFen = BoardConstants.initialFen;
    return GameState(
      board: FenHelper.fenToBoard(initialFen),
      currentTurn: Side.red, // Luật cờ tướng: Quân Đỏ luôn đi trước
      playerSide: playerSide,
      fenHistory: const [initialFen],
      difficulty: difficulty,
      isBoardFlipped: isBoardFlipped,
      isSoundEnabled: isSoundEnabled,
    );
  }

  GameState copyWith({
    List<Piece?>? board,
    Side? currentTurn,
    Side? playerSide,
    int? Function()? selectedIndex,
    List<int>? validMoves,
    Move? Function()? lastMove,
    Move? Function()? hintMove,
    GameStatus? status,
    List<String>? fenHistory,
    bool? isAiThinking,
    AiDifficulty? difficulty,
    bool? isBoardFlipped,
    bool? isSoundEnabled,
  }) {
    return GameState(
      board: board ?? this.board,
      currentTurn: currentTurn ?? this.currentTurn,
      playerSide: playerSide ?? this.playerSide,
      selectedIndex: selectedIndex != null
          ? selectedIndex()
          : this.selectedIndex,
      validMoves: validMoves ?? this.validMoves,
      lastMove: lastMove != null ? lastMove() : this.lastMove,
      hintMove: hintMove != null ? hintMove() : this.hintMove,
      status: status ?? this.status,
      fenHistory: fenHistory ?? this.fenHistory,
      isAiThinking: isAiThinking ?? this.isAiThinking,
      difficulty: difficulty ?? this.difficulty,
      isBoardFlipped: isBoardFlipped ?? this.isBoardFlipped,
      isSoundEnabled: isSoundEnabled ?? this.isSoundEnabled,
    );
  }

  @override
  List<Object?> get props => [
    board,
    currentTurn,
    playerSide,
    selectedIndex,
    validMoves,
    lastMove,
    hintMove,
    status,
    fenHistory,
    isAiThinking,
    difficulty,
    isBoardFlipped,
    isSoundEnabled,
  ];
}
