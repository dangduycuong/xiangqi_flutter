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
    on<SquareTapped>(_onSquareTapped);
    on<UndoRequested>(_onUndoRequested);
    on<DifficultyChanged>(_onDifficultyChanged);
    on<HintRequested>(_onHintRequested);
    on<BoardFlipped>(_onBoardFlipped);
    on<SoundToggled>(_onSoundToggled);
  }

  void _onGameStarted(GameStarted event, Emitter<GameState> emit) {
    emit(
      GameState.initial(
        difficulty: event.difficulty ?? state.difficulty,
        isBoardFlipped: state.isBoardFlipped,
        isSoundEnabled: state.isSoundEnabled,
      ),
    );
  }

  void _onSoundToggled(SoundToggled event, Emitter<GameState> emit) {
    final nextSoundState = !state.isSoundEnabled;
    SoundHelper.isEnabled = nextSoundState;
    if (nextSoundState) {
      SoundHelper.playMove();
    }
    emit(state.copyWith(isSoundEnabled: nextSoundState));
  }

  void _onDifficultyChanged(DifficultyChanged event, Emitter<GameState> emit) {
    emit(state.copyWith(difficulty: event.difficulty));
  }

  void _onBoardFlipped(BoardFlipped event, Emitter<GameState> emit) {
    emit(state.copyWith(isBoardFlipped: !state.isBoardFlipped));
  }

  Future<void> _onHintRequested(
    HintRequested event,
    Emitter<GameState> emit,
  ) async {
    if (state.isAiThinking ||
        state.currentTurn != Side.red ||
        state.status == GameStatus.redWon ||
        state.status == GameStatus.blackWon) {
      return;
    }

    emit(state.copyWith(isAiThinking: true));
    // Luôn dùng cấp độ Khó nhất để gợi ý nước đi chuẩn xác nhất
    final suggestedMove = await _engine.getBestMove(
      state.fenHistory.last,
      AiDifficulty.hard,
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
        state.status == GameStatus.blackWon ||
        state.currentTurn != Side.red) {
      return;
    }

    final tappedIndex = event.index;
    final tappedPiece = state.board[tappedIndex];

    // 1. Chọn quân Đỏ của mình
    if (tappedPiece != null && tappedPiece.side == Side.red) {
      SoundHelper.playMove();
      final moves = MoveValidator.getValidMoves(state.board, tappedIndex);
      emit(state.copyWith(selectedIndex: () => tappedIndex, validMoves: moves));
      return;
    }

    // 2. Di chuyển quân Đỏ đến ô hợp lệ
    if (state.selectedIndex != null && state.validMoves.contains(tappedIndex)) {
      final playerMove = Move(from: state.selectedIndex!, to: tappedIndex);
      final afterPlayerState = _applyMove(state, playerMove);
      emit(afterPlayerState);

      // Kích hoạt lượt của AI (quân Đen)
      if (afterPlayerState.status != GameStatus.redWon &&
          afterPlayerState.status != GameStatus.blackWon) {
        emit(afterPlayerState.copyWith(isAiThinking: true));

        final currentFen = afterPlayerState.fenHistory.last;
        final aiMove = await _engine.getBestMove(
          currentFen,
          afterPlayerState.difficulty,
        );

        if (aiMove != null) {
          final afterAiState = _applyMove(afterPlayerState, aiMove);
          emit(afterAiState.copyWith(isAiThinking: false));
        } else {
          emit(
            afterPlayerState.copyWith(
              isAiThinking: false,
              status: GameStatus.redWon,
            ),
          );
        }
      }
      return;
    }

    // 3. Bỏ chọn
    emit(state.copyWith(selectedIndex: () => null, validMoves: const []));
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
      hintMove: () => null, // Xóa gợi ý cũ sau khi đã đi
      status: nextStatus,
      fenHistory: [...currentState.fenHistory, nextFen],
    );
  }

  void _onUndoRequested(UndoRequested event, Emitter<GameState> emit) {
    if (state.isAiThinking || state.fenHistory.length <= 1) return;

    SoundHelper.playMove();
    final updatedHistory = List<String>.from(state.fenHistory);
    if (state.currentTurn == Side.red && updatedHistory.length >= 3) {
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
      ),
    );
  }
}
