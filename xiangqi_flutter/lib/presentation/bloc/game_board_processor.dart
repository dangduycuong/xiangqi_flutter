import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

class GameBoardProcessor {
  /// Thực hiện một nước đi lên bàn cờ, kiểm tra chiếu/chiếu bí và phát âm thanh tương ứng.
  static GameState applyMove(GameState currentState, Move move) {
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

  /// Khôi phục trạng thái bàn cờ từ danh sách lịch sử FEN sau khi đi lại (Undo) hoặc ép AI.
  static GameState restoreFromHistory(
    GameState currentState,
    StringList updatedHistory, {
    bool isForcingAiMove = false,
    bool recalculatePuzzleMoves = true,
  }) {
    final previousFen = updatedHistory.last;
    final previousBoard = FenHelper.fenToBoard(previousFen);
    final previousTurn = FenHelper.getTurnFromFen(previousFen);

    GameStatus previousStatus = GameStatus.playing;
    if (MoveValidator.isKingInCheck(previousBoard, previousTurn)) {
      previousStatus = GameStatus.check;
    }

    int? restoredMovesLeft = currentState.puzzleMovesLeft;
    if (recalculatePuzzleMoves && currentState.activePuzzle?.maxMoves != null) {
      final playerMovesMade = (updatedHistory.length - 1) ~/ 2;
      restoredMovesLeft =
          (currentState.activePuzzle!.maxMoves! - playerMovesMade).clamp(
            0,
            currentState.activePuzzle!.maxMoves!,
          );
    }

    return currentState.copyWith(
      board: previousBoard,
      currentTurn: previousTurn,
      selectedIndex: () => null,
      validMoves: const [],
      lastMove: () => null,
      hintMove: () => null,
      status: previousStatus,
      fenHistory: updatedHistory,
      isForcingAiMove: isForcingAiMove,
      puzzleMovesLeft: () => restoredMovesLeft,
    );
  }
}
