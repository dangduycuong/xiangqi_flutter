import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

enum GameStatus { playing, check, redWon, blackWon }

enum GameMode { vsAi, twoPlayers }

enum TimeLimit {
  unlimited(seconds: 0, label: 'Không giới hạn'),
  min10(seconds: 600, label: '10 phút'),
  min15(seconds: 900, label: '15 phút'),
  min30(seconds: 1800, label: '30 phút');

  final int seconds;
  final String label;
  const TimeLimit({required this.seconds, required this.label});
}

typedef BoardGrid = List<Piece?>;
typedef IntList = List<int>;
typedef StringList = List<String>;

class GameState extends Equatable {
  final GameMode gameMode;
  final BoardGrid board;
  final Side currentTurn;
  final Side playerSide;
  final bool isPlayerFirst;
  final int? selectedIndex;
  final IntList validMoves;
  final Move? lastMove;
  final Move? hintMove;
  final GameStatus status;
  final StringList fenHistory;
  final bool isAiThinking;
  final AiDifficulty difficulty;
  final bool isBoardFlipped;
  final bool isSoundEnabled;
  final bool isForcingAiMove;
  final TimeLimit timeLimit;
  final int redSecondsLeft;
  final int blackSecondsLeft;
  final AppLanguage language;
  final XiangqiPuzzle? activePuzzle;
  final int? puzzleMovesLeft;

  const GameState({
    this.gameMode = GameMode.vsAi,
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
    this.timeLimit = TimeLimit.unlimited,
    this.redSecondsLeft = 0,
    this.blackSecondsLeft = 0,
    this.language = AppLanguage.vi,
    this.activePuzzle,
    this.puzzleMovesLeft,
  });

  factory GameState.initial({
    GameMode gameMode = GameMode.vsAi,
    AiDifficulty difficulty = AiDifficulty.medium,
    Side playerSide = Side.red,
    bool isPlayerFirst = true,
    bool isBoardFlipped = false,
    bool isSoundEnabled = true,
    TimeLimit timeLimit = TimeLimit.unlimited,
    AppLanguage language = AppLanguage.vi,
  }) {
    final firstSide = isPlayerFirst
        ? playerSide
        : (playerSide == Side.red ? Side.black : Side.red);

    final initialFen = firstSide == Side.red
        ? BoardConstants.initialFenRedFirst
        : BoardConstants.initialFenBlackFirst;

    return GameState(
      gameMode: gameMode,
      board: FenHelper.fenToBoard(initialFen),
      currentTurn: firstSide,
      playerSide: playerSide,
      isPlayerFirst: isPlayerFirst,
      fenHistory: [initialFen],
      difficulty: difficulty,
      isBoardFlipped: isBoardFlipped,
      isSoundEnabled: isSoundEnabled,
      isForcingAiMove: false,
      timeLimit: timeLimit,
      redSecondsLeft: timeLimit.seconds,
      blackSecondsLeft: timeLimit.seconds,
      language: language,
      activePuzzle: null,
    );
  }

  GameState copyWith({
    GameMode? gameMode,
    BoardGrid? board,
    Side? currentTurn,
    Side? playerSide,
    bool? isPlayerFirst,
    int? Function()? selectedIndex,
    IntList? validMoves,
    Move? Function()? lastMove,
    Move? Function()? hintMove,
    GameStatus? status,
    StringList? fenHistory,
    bool? isAiThinking,
    AiDifficulty? difficulty,
    bool? isBoardFlipped,
    bool? isSoundEnabled,
    bool? isForcingAiMove,
    TimeLimit? timeLimit,
    int? redSecondsLeft,
    int? blackSecondsLeft,
    AppLanguage? language,
    XiangqiPuzzle? Function()? activePuzzle,
    int? Function()? puzzleMovesLeft,
  }) {
    return GameState(
      gameMode: gameMode ?? this.gameMode,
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
      timeLimit: timeLimit ?? this.timeLimit,
      redSecondsLeft: redSecondsLeft ?? this.redSecondsLeft,
      blackSecondsLeft: blackSecondsLeft ?? this.blackSecondsLeft,
      language: language ?? this.language,
      activePuzzle: activePuzzle != null ? activePuzzle() : this.activePuzzle,
      puzzleMovesLeft: puzzleMovesLeft != null
          ? puzzleMovesLeft()
          : this.puzzleMovesLeft,
    );
  }

  @override
  List<Object?> get props => [
    gameMode,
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
    timeLimit,
    redSecondsLeft,
    blackSecondsLeft,
    language,
    activePuzzle,
    puzzleMovesLeft,
  ];
}
