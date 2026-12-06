import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

typedef GameEmitter = Emitter<GameState>;

class GameBloc extends Bloc<GameEvent, GameState> {
  final XiangqiEngine _engine;
  Timer? _clockTimer;

  GameBloc({required this._engine}) : super(GameState.initial()) {
    on<GameStarted>(_onGameStarted);
    on<PlayerSideChanged>(_onPlayerSideChanged);
    on<SquareTapped>(_onSquareTapped);
    on<UndoRequested>(_onUndoRequested);
    on<DifficultyChanged>(_onDifficultyChanged);
    on<HintRequested>(_onHintRequested);
    on<BoardFlipped>(_onBoardFlipped);
    on<SoundToggled>(_onSoundToggled);
    on<ForceAiMoveToggled>(_onForceAiMoveToggled);
    on<TimerTicked>(_onTimerTicked);
    on<LanguageChanged>(_onLanguageChanged);
    on<PuzzleStarted>(_onPuzzleStarted);
    _loadSavedSettings();
  }

  @override
  Future<void> close() {
    _clockTimer?.cancel();
    return super.close();
  }

  Future<void> _loadSavedSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedCode = prefs.getString('app_language_code');
    if (savedCode != null) {
      final matched = AppLanguage.values.where((e) => e.code == savedCode);
      if (matched.isNotEmpty) {
        add(LanguageChanged(matched.first));
      }
    }

    final savedSound = prefs.getBool('app_sound_enabled');
    if (savedSound != null && savedSound != state.isSoundEnabled) {
      SoundHelper.isEnabled = false;
      add(const SoundToggled());
      Future.microtask(() => SoundHelper.isEnabled = savedSound);
    }

    final savedSkill = prefs.getInt('app_difficulty_skill');
    if (savedSkill != null) {
      final matchedDiff = AiDifficulty.values.where(
        (d) => d.skillLevel == savedSkill,
      );
      if (matchedDiff.isNotEmpty) {
        add(DifficultyChanged(matchedDiff.first));
      }
    }
  }

  Future<void> _onLanguageChanged(
    LanguageChanged event,
    GameEmitter emit,
  ) async {
    emit(state.copyWith(language: event.language));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language_code', event.language.code);
  }

  void _onPuzzleStarted(PuzzleStarted event, GameEmitter emit) {
    _clockTimer?.cancel();
    final puzzleFen = event.puzzle.fen;
    final board = FenHelper.fenToBoard(puzzleFen);
    final turn = FenHelper.getTurnFromFen(puzzleFen);

    GameStatus status = GameStatus.playing;
    if (MoveValidator.isKingInCheck(board, turn)) {
      status = GameStatus.check;
    }

    emit(
      GameState(
        gameMode: GameMode.vsAi,
        board: board,
        currentTurn: turn,
        playerSide: turn,
        isPlayerFirst: true,
        fenHistory: [puzzleFen],
        difficulty: state.difficulty,
        isBoardFlipped: turn == Side.black,
        isSoundEnabled: state.isSoundEnabled,
        language: state.language,
        status: status,
        activePuzzle: event.puzzle,
        puzzleMovesLeft: event.puzzle.maxMoves,
      ),
    );
  }

  void _startClockIfNeeded(TimeLimit limit) {
    _clockTimer?.cancel();
    if (limit == TimeLimit.unlimited) return;

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const TimerTicked());
    });
  }

  void _onTimerTicked(TimerTicked event, GameEmitter emit) {
    if (state.timeLimit == TimeLimit.unlimited ||
        state.status == GameStatus.redWon ||
        state.status == GameStatus.blackWon) {
      _clockTimer?.cancel();
      return;
    }

    if (state.currentTurn == Side.red) {
      final nextRed = state.redSecondsLeft - 1;
      if (nextRed <= 0) {
        _clockTimer?.cancel();
        SoundHelper.playCaptureOrCheck();
        emit(state.copyWith(redSecondsLeft: 0, status: GameStatus.blackWon));
      } else {
        emit(state.copyWith(redSecondsLeft: nextRed));
      }
    } else {
      final nextBlack = state.blackSecondsLeft - 1;
      if (nextBlack <= 0) {
        _clockTimer?.cancel();
        SoundHelper.playCaptureOrCheck();
        emit(state.copyWith(blackSecondsLeft: 0, status: GameStatus.redWon));
      } else {
        emit(state.copyWith(blackSecondsLeft: nextBlack));
      }
    }
  }

  Future<void> _onGameStarted(GameStarted event, GameEmitter emit) async {
    final targetMode = event.gameMode ?? state.gameMode;
    final targetSide = event.playerSide ?? state.playerSide;
    final targetFirst = event.isPlayerFirst ?? state.isPlayerFirst;
    final targetTimeLimit = event.timeLimit ?? state.timeLimit;

    final initialState = GameState.initial(
      gameMode: targetMode,
      difficulty: event.difficulty ?? state.difficulty,
      playerSide: targetSide,
      isPlayerFirst: targetFirst,
      isBoardFlipped: targetMode == GameMode.vsAi
          ? (targetSide == Side.black)
          : false,
      isSoundEnabled: state.isSoundEnabled,
      timeLimit: targetTimeLimit,
      language: state.language,
    );
    emit(initialState);
    _startClockIfNeeded(targetTimeLimit);

    if (targetMode == GameMode.vsAi && !targetFirst) {
      await _triggerAiTurn(initialState, emit);
    }
  }

  Future<void> _onPlayerSideChanged(
    PlayerSideChanged event,
    GameEmitter emit,
  ) async {
    if (state.isAiThinking || event.playerSide == state.playerSide) return;

    final newSide = event.playerSide;
    final initialState = GameState.initial(
      gameMode: state.gameMode,
      difficulty: state.difficulty,
      playerSide: newSide,
      isPlayerFirst: newSide == Side.red,
      isBoardFlipped: newSide == Side.black,
      isSoundEnabled: state.isSoundEnabled,
      timeLimit: state.timeLimit,
      language: state.language,
    );
    emit(initialState);
    _startClockIfNeeded(state.timeLimit);

    if (state.gameMode == GameMode.vsAi && newSide == Side.black) {
      await _triggerAiTurn(initialState, emit);
    }
  }

  Future<void> _onDifficultyChanged(
    DifficultyChanged event,
    GameEmitter emit,
  ) async {
    emit(state.copyWith(difficulty: event.difficulty));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('app_difficulty_skill', event.difficulty.skillLevel);
  }

  void _onBoardFlipped(BoardFlipped event, GameEmitter emit) {
    emit(state.copyWith(isBoardFlipped: !state.isBoardFlipped));
  }

  Future<void> _onSoundToggled(SoundToggled event, GameEmitter emit) async {
    final nextSoundState = !state.isSoundEnabled;
    SoundHelper.isEnabled = nextSoundState;
    if (nextSoundState) {
      SoundHelper.playMove();
    }
    emit(state.copyWith(isSoundEnabled: nextSoundState));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_sound_enabled', nextSoundState);
  }

  Future<void> _onForceAiMoveToggled(
    ForceAiMoveToggled event,
    GameEmitter emit,
  ) async {
    if (state.gameMode == GameMode.twoPlayers || state.isAiThinking) return;

    if (state.isForcingAiMove) {
      final resumedState = state.copyWith(
        isForcingAiMove: false,
        selectedIndex: () => null,
        validMoves: const [],
      );
      emit(resumedState);
      if (resumedState.currentTurn != resumedState.playerSide) {
        await _triggerAiTurn(resumedState, emit);
      }
      return;
    }

    if (state.currentTurn == state.playerSide) {
      if (state.fenHistory.length < 2) return;

      SoundHelper.playMove();
      final updatedHistory = [...state.fenHistory]..removeLast();
      final previousFen = updatedHistory.last;
      final previousBoard = FenHelper.fenToBoard(previousFen);
      final previousTurn = FenHelper.getTurnFromFen(previousFen);

      GameStatus previousStatus = GameStatus.playing;
      if (MoveValidator.isKingInCheck(previousBoard, previousTurn)) {
        previousStatus = GameStatus.check;
      }

      emit(
        state.copyWith(
          board: previousBoard,
          currentTurn: previousTurn,
          selectedIndex: () => null,
          validMoves: const [],
          lastMove: () => null,
          hintMove: () => null,
          status: previousStatus,
          fenHistory: updatedHistory,
          isForcingAiMove: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isForcingAiMove: true,
          selectedIndex: () => null,
          validMoves: const [],
        ),
      );
    }
  }

  Future<void> _onHintRequested(HintRequested event, GameEmitter emit) async {
    if (state.isAiThinking ||
        state.isForcingAiMove ||
        state.status == GameStatus.redWon ||
        state.status == GameStatus.blackWon) {
      return;
    }
    if (state.gameMode == GameMode.vsAi &&
        state.currentTurn != state.playerSide) {
      return;
    }

    // Chặn tuyệt đối nếu bàn cờ hiện tại sai luật (tránh crash C++ Pikafish)
    if (FenHelper.validateBoard(state.board, state.currentTurn) != null) {
      return;
    }

    emit(state.copyWith(isAiThinking: true));
    final suggestedMove = await _engine.getBestMove(
      state.fenHistory.last,
      AiDifficulty.master,
      fenHistory: state.fenHistory,
    );

    if (suggestedMove != null) {
      final validTargets = MoveValidator.getValidMoves(
        state.board,
        suggestedMove.from,
      );
      emit(
        state.copyWith(
          isAiThinking: false,
          hintMove: () => suggestedMove,
          selectedIndex: () => suggestedMove.from,
          validMoves: validTargets,
        ),
      );
    } else {
      emit(state.copyWith(isAiThinking: false));
    }
  }

  Future<void> _onSquareTapped(SquareTapped event, GameEmitter emit) async {
    if (state.isAiThinking ||
        state.status == GameStatus.redWon ||
        state.status == GameStatus.blackWon) {
      return;
    }

    final canInteract =
        state.gameMode == GameMode.twoPlayers ||
        state.currentTurn == state.playerSide ||
        state.isForcingAiMove;
    if (!canInteract) return;

    final tappedIndex = event.index;
    final tappedPiece = state.board[tappedIndex];

    if (tappedPiece != null && tappedPiece.side == state.currentTurn) {
      SoundHelper.playMove();
      final moves = MoveValidator.getValidMoves(state.board, tappedIndex);
      emit(state.copyWith(selectedIndex: () => tappedIndex, validMoves: moves));
      return;
    }

    if (state.selectedIndex != null && state.validMoves.contains(tappedIndex)) {
      final move = Move(from: state.selectedIndex!, to: tappedIndex);
      final wasForcingAi = state.isForcingAiMove;

      final nextState = _applyMove(state, move);
      final isWonByPlayer =
          nextState.status == GameStatus.redWon ||
          nextState.status == GameStatus.blackWon;

      int? nextMovesLeft = state.puzzleMovesLeft;
      GameStatus finalStatus = nextState.status;

      if (!wasForcingAi && nextMovesLeft != null) {
        nextMovesLeft = nextMovesLeft - 1;
        if (!isWonByPlayer && nextMovesLeft <= 0) {
          finalStatus = state.playerSide == Side.red
              ? GameStatus.blackWon
              : GameStatus.redWon;
          SoundHelper.playCaptureOrCheck();
        }
      }

      final updatedState = nextState.copyWith(
        isForcingAiMove: false,
        status: finalStatus,
        puzzleMovesLeft: () => nextMovesLeft,
      );
      emit(updatedState);

      if (updatedState.status == GameStatus.redWon ||
          updatedState.status == GameStatus.blackWon) {
        _clockTimer?.cancel();
        return;
      }

      if (state.gameMode == GameMode.vsAi &&
          !wasForcingAi &&
          updatedState.currentTurn != updatedState.playerSide) {
        await _triggerAiTurn(updatedState, emit);
      }
      return;
    }

    emit(state.copyWith(selectedIndex: () => null, validMoves: const []));
  }

  Future<void> _triggerAiTurn(GameState currentState, GameEmitter emit) async {
    // Chặn tuyệt đối nếu bàn cờ hiện tại sai luật (tránh crash C++ Pikafish)
    if (FenHelper.validateBoard(currentState.board, currentState.currentTurn) !=
        null) {
      _clockTimer?.cancel();
      emit(currentState.copyWith(isAiThinking: false));
      return;
    }

    emit(currentState.copyWith(isAiThinking: true));
    final currentFen = currentState.fenHistory.last;
    final aiMove = await _engine.getBestMove(
      currentFen,
      currentState.difficulty,
      fenHistory: currentState.fenHistory,
    );
    if (aiMove != null) {
      final afterAiState = _applyMove(currentState, aiMove);
      if (afterAiState.status == GameStatus.redWon ||
          afterAiState.status == GameStatus.blackWon) {
        _clockTimer?.cancel();
      }
      emit(afterAiState.copyWith(isAiThinking: false));
    } else {
      _clockTimer?.cancel();
      emit(
        currentState.copyWith(
          isAiThinking: false,
          status: currentState.playerSide == Side.red
              ? GameStatus.redWon
              : GameStatus.blackWon,
        ),
      );
    }
  }

  GameState _applyMove(GameState currentState, Move move) {
    final isCapture = currentState.board[move.to] != null;
    final movingPiece = currentState.board[move.from]!;
    final nextBoard = [...currentState.board];
    nextBoard[move.to] = movingPiece;
    nextBoard[move.from] = null;
    final nextTurn = currentState.currentTurn == Side.red
        ? Side.black
        : Side.red;
    final nextFen = FenHelper.boardToFen(nextBoard, nextTurn);
    GameStatus nextStatus = GameStatus.playing;
    if (MoveValidator.isCheckmate(nextBoard, nextTurn)) {
      nextStatus = currentState.currentTurn == Side.red
          ? GameStatus.redWon
          : GameStatus.blackWon;
      SoundHelper.playCaptureOrCheck();
    } else if (MoveValidator.isKingInCheck(nextBoard, nextTurn)) {
      nextStatus = GameStatus.check;
      SoundHelper.playCaptureOrCheck();
    } else if (isCapture) {
      SoundHelper.playCaptureOrCheck();
    } else {
      SoundHelper.playMove();
    }
    return currentState.copyWith(
      board: nextBoard,
      currentTurn: nextTurn,
      selectedIndex: () => null,
      validMoves: const [],
      lastMove: () => move,
      hintMove: () => null,
      status: nextStatus,
      fenHistory: [...currentState.fenHistory, nextFen],
    );
  }

  void _onUndoRequested(UndoRequested event, GameEmitter emit) {
    if (state.isAiThinking) return;
    if (state.gameMode == GameMode.twoPlayers) {
      if (state.fenHistory.length < 2) return;
      SoundHelper.playMove();
      final updatedHistory = [...state.fenHistory]..removeLast();
      _restoreFromHistory(updatedHistory, emit);
      return;
    }
    final minHistoryLength = state.isPlayerFirst ? 2 : 3;
    if (state.fenHistory.length < minHistoryLength) return;
    SoundHelper.playMove();
    final updatedHistory = [...state.fenHistory];
    if (state.currentTurn == state.playerSide && updatedHistory.length >= 3) {
      updatedHistory.removeLast();
      updatedHistory.removeLast();
    } else {
      updatedHistory.removeLast();
    }
    _restoreFromHistory(updatedHistory, emit);
  }

  void _restoreFromHistory(StringList updatedHistory, GameEmitter emit) {
    final previousFen = updatedHistory.last;
    final previousBoard = FenHelper.fenToBoard(previousFen);
    final previousTurn = FenHelper.getTurnFromFen(previousFen);
    GameStatus previousStatus = GameStatus.playing;
    if (MoveValidator.isKingInCheck(previousBoard, previousTurn)) {
      previousStatus = GameStatus.check;
    }

    int? restoredMovesLeft;
    if (state.activePuzzle?.maxMoves != null) {
      final playerMovesMade = (updatedHistory.length - 1) ~/ 2;
      restoredMovesLeft = (state.activePuzzle!.maxMoves! - playerMovesMade)
          .clamp(0, state.activePuzzle!.maxMoves!);
    }

    emit(
      state.copyWith(
        board: previousBoard,
        currentTurn: previousTurn,
        selectedIndex: () => null,
        validMoves: const [],
        lastMove: () => null,
        hintMove: () => null,
        status: previousStatus,
        fenHistory: updatedHistory,
        isForcingAiMove: false,
        puzzleMovesLeft: () => restoredMovesLeft,
      ),
    );
    _startClockIfNeeded(state.timeLimit);
  }
}
