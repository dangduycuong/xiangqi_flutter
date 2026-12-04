import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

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
  }

  @override
  Future<void> close() {
    _clockTimer?.cancel();
    return super.close();
  }

  void _startClockIfNeeded(TimeLimit limit) {
    _clockTimer?.cancel();
    if (limit == TimeLimit.unlimited) return;

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const TimerTicked());
    });
  }

  void _onTimerTicked(TimerTicked event, Emitter<GameState> emit) {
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

  Future<void> _onGameStarted(
    GameStarted event,
    Emitter<GameState> emit,
  ) async {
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
    );
    emit(initialState);
    _startClockIfNeeded(targetTimeLimit);

    if (targetMode == GameMode.vsAi && !targetFirst) {
      await _triggerAiTurn(initialState, emit);
    }
  }

  Future<void> _onPlayerSideChanged(
    PlayerSideChanged event,
    Emitter<GameState> emit,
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
    );
    emit(initialState);
    _startClockIfNeeded(state.timeLimit);

    if (state.gameMode == GameMode.vsAi && newSide == Side.black) {
      await _triggerAiTurn(initialState, emit);
    }
  }

  void _onDifficultyChanged(DifficultyChanged event, Emitter<GameState> emit) {
    emit(state.copyWith(difficulty: event.difficulty));
  }

  void _onBoardFlipped(BoardFlipped event, Emitter<GameState> emit) {
    emit(state.copyWith(isBoardFlipped: !state.isBoardFlipped));
  }

  void _onSoundToggled(SoundToggled event, Emitter<GameState> emit) {
    final nextSoundState = !state.isSoundEnabled;
    SoundHelper.isEnabled = nextSoundState;
    if (nextSoundState) {
      SoundHelper.playMove();
    }
    emit(state.copyWith(isSoundEnabled: nextSoundState));
  }

  Future<void> _onForceAiMoveToggled(
    ForceAiMoveToggled event,
    Emitter<GameState> emit,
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
      final updatedHistory = List<String>.from(state.fenHistory)..removeLast();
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

  Future<void> _onHintRequested(
    HintRequested event,
    Emitter<GameState> emit,
  ) async {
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

  Future<void> _onSquareTapped(
    SquareTapped event,
    Emitter<GameState> emit,
  ) async {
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

    // 1. Chọn quân thuộc phe đang có lượt đi
    if (tappedPiece != null && tappedPiece.side == state.currentTurn) {
      SoundHelper.playMove();
      final moves = MoveValidator.getValidMoves(state.board, tappedIndex);
      emit(state.copyWith(selectedIndex: () => tappedIndex, validMoves: moves));
      return;
    }

    // 2. Di chuyển quân đến ô hợp lệ
    if (state.selectedIndex != null && state.validMoves.contains(tappedIndex)) {
      final move = Move(from: state.selectedIndex!, to: tappedIndex);
      final wasForcingAi = state.isForcingAiMove;

      final nextState = _applyMove(
        state,
        move,
      ).copyWith(isForcingAiMove: false);
      emit(nextState);

      if (nextState.status == GameStatus.redWon ||
          nextState.status == GameStatus.blackWon) {
        _clockTimer?.cancel();
        return;
      }

      if (state.gameMode == GameMode.vsAi &&
          !wasForcingAi &&
          nextState.currentTurn != nextState.playerSide) {
        await _triggerAiTurn(nextState, emit);
      }
      return;
    }

    // 3. Bỏ chọn
    emit(state.copyWith(selectedIndex: () => null, validMoves: const []));
  }

  Future<void> _triggerAiTurn(
    GameState currentState,
    Emitter<GameState> emit,
  ) async {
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
    final nextBoard = List<Piece?>.from(currentState.board);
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

  void _onUndoRequested(UndoRequested event, Emitter<GameState> emit) {
    if (state.isAiThinking) return;

    // Chế độ 2 người chơi: Chỉ cần có ít nhất 1 nước đi (fenHistory >= 2) là lùi 1 nước
    if (state.gameMode == GameMode.twoPlayers) {
      if (state.fenHistory.length < 2) return;
      SoundHelper.playMove();
      final updatedHistory = List<String>.from(state.fenHistory)..removeLast();
      _restoreFromHistory(updatedHistory, emit);
      return;
    }

    // Chế độ Đấu với Máy: Lùi 2 nước để trả về đúng lượt người chơi
    final minHistoryLength = state.isPlayerFirst ? 2 : 3;
    if (state.fenHistory.length < minHistoryLength) return;

    SoundHelper.playMove();
    final updatedHistory = List<String>.from(state.fenHistory);
    if (state.currentTurn == state.playerSide && updatedHistory.length >= 3) {
      updatedHistory.removeLast();
      updatedHistory.removeLast();
    } else {
      updatedHistory.removeLast();
    }

    _restoreFromHistory(updatedHistory, emit);
  }

  void _restoreFromHistory(
    List<String> updatedHistory,
    Emitter<GameState> emit,
  ) {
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
        isForcingAiMove: false,
      ),
    );
    _startClockIfNeeded(state.timeLimit);
  }
}
