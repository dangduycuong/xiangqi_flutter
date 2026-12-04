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
  final bool isPlayerFirst;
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
  final bool isForcingAiMove;

  const GameState({
    required this.board,
    required this.currentTurn,
    this.playerSide = Side.red,
    this.isPlayerFirst = true,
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
    this.isForcingAiMove = false,
  });

  factory GameState.initial({
    AiDifficulty difficulty = AiDifficulty.medium,
    Side playerSide = Side.red,
    bool isPlayerFirst = true,
    bool isBoardFlipped = false,
    bool isSoundEnabled = true,
  }) {
    final firstSide = isPlayerFirst
        ? playerSide
        : (playerSide == Side.red ? Side.black : Side.red);

    final initialFen = firstSide == Side.red
        ? BoardConstants.initialFenRedFirst
        : BoardConstants.initialFenBlackFirst;

    return GameState(
      board: FenHelper.fenToBoard(initialFen),
      currentTurn: firstSide,
      playerSide: playerSide,
      isPlayerFirst: isPlayerFirst,
      fenHistory: [initialFen],
      difficulty: difficulty,
      isBoardFlipped: isBoardFlipped,
      isSoundEnabled: isSoundEnabled,
      isForcingAiMove: false,
    );
  }

  GameState copyWith({
    List<Piece?>? board,
    Side? currentTurn,
    Side? playerSide,
    bool? isPlayerFirst,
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
    bool? isForcingAiMove,
  }) {
    return GameState(
      board: board ?? this.board,
      currentTurn: currentTurn ?? this.currentTurn,
      playerSide: playerSide ?? this.playerSide,
      isPlayerFirst: isPlayerFirst ?? this.isPlayerFirst,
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
      isForcingAiMove: isForcingAiMove ?? this.isForcingAiMove,
    );
  }

  @override
  List<Object?> get props => [
    board,
    currentTurn,
    playerSide,
    isPlayerFirst,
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
    isForcingAiMove,
  ];
}
