import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

class GameBoardProcessor {
  /// Thực hiện một nước đi lên bàn cờ, tự động lật quân nếu đang úp, kiểm tra chiếu/chiếu bí.
  static GameState applyMove(GameState currentState, Move move) {
    final targetPiece = currentState.board[move.to];
    final isCapture = targetPiece != null;
    final rawPiece = currentState.board[move.from]!;
    final revealedPiece = rawPiece.isFaceDown
        ? rawPiece.copyWith(isFaceDown: false)
        : rawPiece;

    final nextBoard = [...currentState.board];
    nextBoard[move.to] = revealedPiece;
    nextBoard[move.from] = null;

    final nextCaptured = isCapture
        ? [...currentState.capturedPieces, targetPiece]
        : currentState.capturedPieces;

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
      boardHistory: [...currentState.boardHistory, nextBoard],
      capturedPieces: nextCaptured,
      capturedHistory: [...currentState.capturedHistory, nextCaptured],
      currentTurn: nextTurn,
      selectedIndex: () => null,
      validMoves: const [],
      lastMove: () => move,
      hintMove: () => null,
      status: nextStatus,
      fenHistory: [...currentState.fenHistory, nextFen],
    );
  }

  /// Khôi phục trạng thái bàn cờ từ lịch sử sau khi đi lại (Undo) hoặc ép AI.
  static GameState restoreFromHistory(
    GameState currentState,
    StringList updatedHistory, {
    List<BoardGrid>? updatedBoardHistory,
    bool isForcingAiMove = false,
    bool recalculatePuzzleMoves = true,
  }) {
    final previousFen = updatedHistory.last;
    final previousBoard =
        (updatedBoardHistory != null && updatedBoardHistory.isNotEmpty)
        ? [...updatedBoardHistory.last]
        : FenHelper.fenToBoard(previousFen);
    final previousTurn = FenHelper.getTurnFromFen(previousFen);

    final targetLen = updatedHistory.length;
    final updatedCapturedHistory = currentState.capturedHistory.length >= targetLen
        ? currentState.capturedHistory.sublist(0, targetLen)
        : [currentState.capturedPieces];
    final previousCaptured = updatedCapturedHistory.isNotEmpty
        ? [...updatedCapturedHistory.last]
        : <Piece>[];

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
      boardHistory: updatedBoardHistory ?? currentState.boardHistory,
      capturedPieces: previousCaptured,
      capturedHistory: updatedCapturedHistory,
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
