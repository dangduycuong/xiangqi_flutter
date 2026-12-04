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
  }

  Future<void> _onGameStarted(
    GameStarted event,
    Emitter<GameState> emit,
  ) async {
    final targetSide = event.playerSide ?? state.playerSide;
    final targetFirst = event.isPlayerFirst ?? state.isPlayerFirst;

    final initialState = GameState.initial(
      difficulty: event.difficulty ?? state.difficulty,
      playerSide: targetSide,
      isPlayerFirst: targetFirst,
      isBoardFlipped: targetSide == Side.black,
      isSoundEnabled: state.isSoundEnabled,
    );
    emit(initialState);

    if (!targetFirst) {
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
      difficulty: state.difficulty,
      playerSide: newSide,
      isPlayerFirst: newSide == Side.red,
      isBoardFlipped: newSide == Side.black,
      isSoundEnabled: state.isSoundEnabled,
    );
    emit(initialState);

    if (newSide == Side.black) {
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
    if (state.isAiThinking) return;

    // Nếu đang bật ép nước mà bấm lại -> Hủy chế độ ép và để máy tự tính tiếp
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

    // Nếu đang ở lượt người chơi (máy vừa đi xong 1 nước) -> Lùi lại 1 nước của máy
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
      // Nếu đang là lượt máy -> Mở khóa để người chơi tự đi thay máy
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
        state.currentTurn != state.playerSide ||
        state.status == GameStatus.redWon ||
        state.status == GameStatus.blackWon) {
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
        state.currentTurn == state.playerSide || state.isForcingAiMove;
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

      if (!wasForcingAi &&
          nextState.currentTurn != nextState.playerSide &&
          nextState.status != GameStatus.redWon &&
          nextState.status != GameStatus.blackWon) {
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
      emit(afterAiState.copyWith(isAiThinking: false));
    } else {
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
    final minHistoryLength = state.isPlayerFirst ? 2 : 3;
    if (state.isAiThinking || state.fenHistory.length < minHistoryLength)
      return;

    SoundHelper.playMove();
    final updatedHistory = List<String>.from(state.fenHistory);
    if (state.currentTurn == state.playerSide && updatedHistory.length >= 3) {
      updatedHistory.removeLast();
      updatedHistory.removeLast();
    } else {
      updatedHistory.removeLast();
    }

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
  }
}
