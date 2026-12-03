import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  GameBloc() : super(GameState.initial()) {
    on<GameStarted>(_onGameStarted);
    on<SquareTapped>(_onSquareTapped);
    on<UndoRequested>(_onUndoRequested);
  }

  void _onGameStarted(GameStarted event, Emitter<GameState> emit) {
    emit(GameState.initial());
  }

  void _onSquareTapped(SquareTapped event, Emitter<GameState> emit) {
    // Khóa bàn cờ nếu ván đấu đã kết thúc
    if (state.status == GameStatus.redWon ||
        state.status == GameStatus.blackWon) {
      return;
    }

    final tappedIndex = event.index;
    final tappedPiece = state.board[tappedIndex];

    // Trường hợp 1: Chạm vào quân cờ cùng phe với lượt hiện tại -> Chọn quân đó
    if (tappedPiece != null && tappedPiece.side == state.currentTurn) {
      final moves = MoveValidator.getValidMoves(state.board, tappedIndex);
      emit(state.copyWith(selectedIndex: () => tappedIndex, validMoves: moves));
      return;
    }

    // Trường hợp 2: Đã chọn quân trước đó và chạm vào một ô hợp lệ -> Di chuyển
    if (state.selectedIndex != null && state.validMoves.contains(tappedIndex)) {
      final fromIndex = state.selectedIndex!;
      final movingPiece = state.board[fromIndex]!;

      // Cập nhật mảng bàn cờ mới
      final nextBoard = List<Piece?>.from(state.board);
      nextBoard[tappedIndex] = movingPiece;
      nextBoard[fromIndex] = null;

      final nextTurn = state.currentTurn == Side.red ? Side.black : Side.red;
      final nextFen = FenHelper.boardToFen(nextBoard, nextTurn);

      // Kiểm tra chiếu tướng / chiếu bí đối phương
      GameStatus nextStatus = GameStatus.playing;
      if (MoveValidator.isCheckmate(nextBoard, nextTurn)) {
        nextStatus = state.currentTurn == Side.red
            ? GameStatus.redWon
            : GameStatus.blackWon;
      } else if (MoveValidator.isKingInCheck(nextBoard, nextTurn)) {
        nextStatus = GameStatus.check;
      }

      emit(
        state.copyWith(
          board: nextBoard,
          currentTurn: nextTurn,
          selectedIndex: () => null,
          validMoves: const [],
          lastMove: () => Move(from: fromIndex, to: tappedIndex),
          status: nextStatus,
          fenHistory: [...state.fenHistory, nextFen],
        ),
      );
      return;
    }

    // Trường hợp 3: Chạm ra ngoài hoặc ô không hợp lệ -> Bỏ chọn
    emit(state.copyWith(selectedIndex: () => null, validMoves: const []));
  }

  void _onUndoRequested(UndoRequested event, Emitter<GameState> emit) {
    if (state.fenHistory.length <= 1) return;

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
        status: previousStatus,
        fenHistory: updatedHistory,
      ),
    );
  }
}
