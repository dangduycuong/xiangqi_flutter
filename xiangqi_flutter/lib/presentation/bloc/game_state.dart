import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/mystery_board_helper.dart';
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
typedef PieceList = List<Piece>;
typedef IntList = List<int>;
typedef StringList = List<String>;

class GameState extends Equatable {
  final GameMode gameMode;
  final bool isMysteryMode;
  final BoardGrid board;
  final List<BoardGrid> boardHistory;
  final PieceList capturedPieces;
  final List<PieceList> capturedHistory;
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
  final bool isForcingAiMove;
  final TimeLimit timeLimit;
  final int redSecondsLeft;
  final int blackSecondsLeft;
  final XiangqiPuzzle? activePuzzle;
  final int? puzzleMovesLeft;

  const GameState({
    this.gameMode = GameMode.vsAi,
    this.isMysteryMode = false,
    required this.board,
    this.boardHistory = const [],
    this.capturedPieces = const [],
    this.capturedHistory = const [[]],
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
    this.isForcingAiMove = false,
    this.timeLimit = TimeLimit.unlimited,
    this.redSecondsLeft = 0,
    this.blackSecondsLeft = 0,
    this.activePuzzle,
    this.puzzleMovesLeft,
  });

  factory GameState.initial({
    GameMode gameMode = GameMode.vsAi,
    bool isMysteryMode = false,
    AiDifficulty difficulty = AiDifficulty.medium,
    Side playerSide = Side.red,
    bool isPlayerFirst = true,
    bool isBoardFlipped = false,
    TimeLimit timeLimit = TimeLimit.unlimited,
  }) {
    final firstSide = isPlayerFirst
        ? playerSide
        : (playerSide == Side.red ? Side.black : Side.red);

    final initialBoard = isMysteryMode
        ? MysteryBoardHelper.createShuffledMysteryBoard()
        : FenHelper.fenToBoard(
            firstSide == Side.red
                ? BoardConstants.initialFenRedFirst
                : BoardConstants.initialFenBlackFirst,
          );

    final initialFen = FenHelper.boardToFen(initialBoard, firstSide);

    return GameState(
      gameMode: gameMode,
      isMysteryMode: isMysteryMode,
      board: initialBoard,
      boardHistory: [initialBoard],
      capturedPieces: const [],
      capturedHistory: const [[]],
      currentTurn: firstSide,
      playerSide: playerSide,
      isPlayerFirst: isPlayerFirst,
      fenHistory: [initialFen],
      difficulty: difficulty,
      isBoardFlipped: isBoardFlipped,
      isForcingAiMove: false,
      timeLimit: timeLimit,
      redSecondsLeft: timeLimit.seconds,
      blackSecondsLeft: timeLimit.seconds,
      activePuzzle: null,
    );
  }

  GameState copyWith({
    GameMode? gameMode,
    bool? isMysteryMode,
    BoardGrid? board,
    List<BoardGrid>? boardHistory,
    PieceList? capturedPieces,
    List<PieceList>? capturedHistory,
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
    bool? isForcingAiMove,
    TimeLimit? timeLimit,
    int? redSecondsLeft,
    int? blackSecondsLeft,
    XiangqiPuzzle? Function()? activePuzzle,
    int? Function()? puzzleMovesLeft,
  }) {
    return GameState(
      gameMode: gameMode ?? this.gameMode,
      isMysteryMode: isMysteryMode ?? this.isMysteryMode,
      board: board ?? this.board,
      boardHistory: boardHistory ?? this.boardHistory,
      capturedPieces: capturedPieces ?? this.capturedPieces,
      capturedHistory: capturedHistory ?? this.capturedHistory,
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
      isForcingAiMove: isForcingAiMove ?? this.isForcingAiMove,
      timeLimit: timeLimit ?? this.timeLimit,
      redSecondsLeft: redSecondsLeft ?? this.redSecondsLeft,
      blackSecondsLeft: blackSecondsLeft ?? this.blackSecondsLeft,
      activePuzzle: activePuzzle != null ? activePuzzle() : this.activePuzzle,
      puzzleMovesLeft: puzzleMovesLeft != null
          ? puzzleMovesLeft()
          : this.puzzleMovesLeft,
    );
  }

  @override
  List<Object?> get props => [
    gameMode,
    isMysteryMode,
    board,
    boardHistory,
    capturedPieces,
    capturedHistory,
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
    isForcingAiMove,
    timeLimit,
    redSecondsLeft,
    blackSecondsLeft,
    activePuzzle,
    puzzleMovesLeft,
  ];
}
