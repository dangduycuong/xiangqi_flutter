import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_ai_coordinator.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_board_processor.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_settings_storage.dart';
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
    final saved = await GameSettingsStorage.load();
    if (saved.language != null) add(LanguageChanged(saved.language!));
    if (saved.isSoundEnabled != null &&
        saved.isSoundEnabled != state.isSoundEnabled) {
      SoundHelper.isEnabled = false;
      add(const SoundToggled());
      Future.microtask(() => SoundHelper.isEnabled = saved.isSoundEnabled!);
    }
    if (saved.difficulty != null) add(DifficultyChanged(saved.difficulty!));
  }

  Future<void> _onLanguageChanged(LanguageChanged e, GameEmitter emit) async {
    emit(state.copyWith(language: e.language));
    await GameSettingsStorage.saveLanguage(e.language);
  }

  Future<void> _onDifficultyChanged(
    DifficultyChanged e,
    GameEmitter emit,
  ) async {
    emit(state.copyWith(difficulty: e.difficulty));
    await GameSettingsStorage.saveDifficulty(e.difficulty);
  }

  void _onBoardFlipped(BoardFlipped e, GameEmitter emit) {
    emit(state.copyWith(isBoardFlipped: !state.isBoardFlipped));
  }

  Future<void> _onSoundToggled(SoundToggled e, GameEmitter emit) async {
    final nextSound = !state.isSoundEnabled;
    SoundHelper.isEnabled = nextSound;
    if (nextSound) SoundHelper.playMove();
    emit(state.copyWith(isSoundEnabled: nextSound));
    await GameSettingsStorage.saveSoundEnabled(nextSound);
  }

  void _onPuzzleStarted(PuzzleStarted e, GameEmitter emit) {
    _clockTimer?.cancel();
    final fen = e.puzzle.fen;
    final board = FenHelper.fenToBoard(fen);
    final turn = FenHelper.getTurnFromFen(fen);
    emit(
      GameState(
        gameMode: GameMode.vsAi,
        board: board,
        currentTurn: turn,
        playerSide: turn,
        isPlayerFirst: true,
        fenHistory: [fen],
        difficulty: state.difficulty,
        isBoardFlipped: turn == Side.black,
        isSoundEnabled: state.isSoundEnabled,
        language: state.language,
        status: MoveValidator.isKingInCheck(board, turn)
            ? GameStatus.check
            : GameStatus.playing,
        activePuzzle: e.puzzle,
        puzzleMovesLeft: e.puzzle.maxMoves,
      ),
    );
  }

  void _startClockIfNeeded(TimeLimit limit) {
    _clockTimer?.cancel();
    if (limit == TimeLimit.unlimited) return;
    _clockTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => add(const TimerTicked()),
    );
  }

  void _onTimerTicked(TimerTicked e, GameEmitter emit) {
    if (state.timeLimit == TimeLimit.unlimited ||
        state.status == GameStatus.redWon ||
        state.status == GameStatus.blackWon) {
      _clockTimer?.cancel();
      return;
    }
    final isRed = state.currentTurn == Side.red;
    final nextSec = (isRed ? state.redSecondsLeft : state.blackSecondsLeft) - 1;
    if (nextSec <= 0) {
      _clockTimer?.cancel();
      SoundHelper.playCaptureOrCheck();
      emit(
        isRed
            ? state.copyWith(redSecondsLeft: 0, status: GameStatus.blackWon)
            : state.copyWith(blackSecondsLeft: 0, status: GameStatus.redWon),
      );
    } else {
      emit(
        isRed
            ? state.copyWith(redSecondsLeft: nextSec)
            : state.copyWith(blackSecondsLeft: nextSec),
      );
    }
  }

  Future<void> _onGameStarted(GameStarted e, GameEmitter emit) async {
    final mode = e.gameMode ?? state.gameMode;
    final side = e.playerSide ?? state.playerSide;
    final first = e.isPlayerFirst ?? state.isPlayerFirst;
    final limit = e.timeLimit ?? state.timeLimit;
    final initialState = GameState.initial(
      gameMode: mode,
      difficulty: e.difficulty ?? state.difficulty,
      playerSide: side,
      isPlayerFirst: first,
      isBoardFlipped: mode == GameMode.vsAi ? (side == Side.black) : false,
      isSoundEnabled: state.isSoundEnabled,
      timeLimit: limit,
      language: state.language,
    );
    emit(initialState);
    _startClockIfNeeded(limit);
    if (mode == GameMode.vsAi && !first) {
      await _triggerAiTurn(initialState, emit);
    }
  }

  Future<void> _onPlayerSideChanged(
    PlayerSideChanged e,
    GameEmitter emit,
  ) async {
    if (state.isAiThinking || e.playerSide == state.playerSide) return;
    final initialState = GameState.initial(
      gameMode: state.gameMode,
      difficulty: state.difficulty,
      playerSide: e.playerSide,
      isPlayerFirst: e.playerSide == Side.red,
      isBoardFlipped: e.playerSide == Side.black,
      isSoundEnabled: state.isSoundEnabled,
      timeLimit: state.timeLimit,
      language: state.language,
    );
    emit(initialState);
    _startClockIfNeeded(state.timeLimit);
    if (state.gameMode == GameMode.vsAi && e.playerSide == Side.black) {
      await _triggerAiTurn(initialState, emit);
    }
  }

  Future<void> _onForceAiMoveToggled(
    ForceAiMoveToggled e,
    GameEmitter emit,
  ) async {
    if (state.gameMode == GameMode.twoPlayers || state.isAiThinking) return;
    if (state.isForcingAiMove) {
      final resumed = state.copyWith(
        isForcingAiMove: false,
        selectedIndex: () => null,
        validMoves: const [],
      );
      emit(resumed);
      if (resumed.currentTurn != resumed.playerSide) {
        await _triggerAiTurn(resumed, emit);
      }
      return;
    }
    if (state.currentTurn == state.playerSide) {
      if (state.fenHistory.length < 2) return;
      SoundHelper.playMove();
      emit(
        GameBoardProcessor.restoreFromHistory(
          state,
          [...state.fenHistory]..removeLast(),
          isForcingAiMove: true,
          recalculatePuzzleMoves: false,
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

  Future<void> _onHintRequested(HintRequested e, GameEmitter emit) async {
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
    if (FenHelper.validateBoard(state.board, state.currentTurn) != null) {
      return;
    }
    emit(state.copyWith(isAiThinking: true));
    emit(
      await GameAiCoordinator.fetchHint(engine: _engine, currentState: state),
    );
  }

  Future<void> _onSquareTapped(SquareTapped e, GameEmitter emit) async {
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

    final tappedPiece = state.board[e.index];
    if (tappedPiece != null && tappedPiece.side == state.currentTurn) {
      SoundHelper.playMove();
      emit(
        state.copyWith(
          selectedIndex: () => e.index,
          validMoves: MoveValidator.getValidMoves(state.board, e.index),
        ),
      );
      return;
    }

    if (state.selectedIndex != null && state.validMoves.contains(e.index)) {
      final wasForcingAi = state.isForcingAiMove;
      final nextState = GameBoardProcessor.applyMove(
        state,
        Move(from: state.selectedIndex!, to: e.index),
      );
      final isWon =
          nextState.status == GameStatus.redWon ||
          nextState.status == GameStatus.blackWon;
      int? movesLeft = state.puzzleMovesLeft;
      GameStatus finalStatus = nextState.status;

      if (!wasForcingAi && movesLeft != null) {
        movesLeft--;
        if (!isWon && movesLeft <= 0) {
          finalStatus = state.playerSide == Side.red
              ? GameStatus.blackWon
              : GameStatus.redWon;
          SoundHelper.playCaptureOrCheck();
        }
      }

      final updated = nextState.copyWith(
        isForcingAiMove: false,
        status: finalStatus,
        puzzleMovesLeft: () => movesLeft,
      );
      emit(updated);

      if (updated.status == GameStatus.redWon ||
          updated.status == GameStatus.blackWon) {
        _clockTimer?.cancel();
        return;
      }
      if (state.gameMode == GameMode.vsAi &&
          !wasForcingAi &&
          updated.currentTurn != updated.playerSide) {
        await _triggerAiTurn(updated, emit);
      }
      return;
    }
    emit(state.copyWith(selectedIndex: () => null, validMoves: const []));
  }

  Future<void> _triggerAiTurn(GameState currentState, GameEmitter emit) async {
    emit(currentState.copyWith(isAiThinking: true));
    emit(
      await GameAiCoordinator.executeAiTurn(
        engine: _engine,
        currentState: currentState,
        onGameEnded: () => _clockTimer?.cancel(),
      ),
    );
  }

  void _onUndoRequested(UndoRequested e, GameEmitter emit) {
    if (state.isAiThinking) return;
    final minLen = state.gameMode == GameMode.twoPlayers
        ? 2
        : (state.isPlayerFirst ? 2 : 3);
    if (state.fenHistory.length < minLen) return;

    SoundHelper.playMove();
    final history = [...state.fenHistory]..removeLast();
    if (state.gameMode == GameMode.vsAi &&
        state.currentTurn == state.playerSide &&
        history.length >= 2) {
      history.removeLast();
    }
    emit(GameBoardProcessor.restoreFromHistory(state, history));
    _startClockIfNeeded(state.timeLimit);
  }
}
