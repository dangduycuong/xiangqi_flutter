import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/mystery_ai_engine.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_board_processor.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

class GameAiCoordinator {
  /// Tính toán và thực hiện nước đi của AI, trả về trạng thái mới sau lượt AI.
  static Future<GameState> executeAiTurn({
    required XiangqiEngine engine,
    required GameState currentState,
    required void Function() onGameEnded,
  }) async {
    if (currentState.isMysteryMode) {
      final mysteryMove = await MysteryAiEngine.findBestMove(
        board: currentState.board,
        side: currentState.currentTurn,
        difficulty: currentState.difficulty,
        fenHistory: currentState.fenHistory,
      );

      if (mysteryMove != null) {
        final afterAiState = GameBoardProcessor.applyMove(
          currentState,
          mysteryMove,
        );
        if (afterAiState.status == GameStatus.redWon ||
            afterAiState.status == GameStatus.blackWon) {
          onGameEnded();
        }
        return afterAiState.copyWith(isAiThinking: false);
      }

      onGameEnded();
      return currentState.copyWith(
        isAiThinking: false,
        status: currentState.playerSide == Side.red
            ? GameStatus.redWon
            : GameStatus.blackWon,
      );
    }

    if (FenHelper.validateBoard(currentState.board, currentState.currentTurn) !=
        null) {
      onGameEnded();
      return currentState.copyWith(isAiThinking: false);
    }

    final currentFen = currentState.fenHistory.last;
    final aiMove = await engine.getBestMove(
      currentFen,
      currentState.difficulty,
      fenHistory: currentState.fenHistory,
    );

    if (aiMove != null) {
      final afterAiState = GameBoardProcessor.applyMove(currentState, aiMove);
      if (afterAiState.status == GameStatus.redWon ||
          afterAiState.status == GameStatus.blackWon) {
        onGameEnded();
      }
      return afterAiState.copyWith(isAiThinking: false);
    }

    onGameEnded();
    return currentState.copyWith(
      isAiThinking: false,
      status: currentState.playerSide == Side.red
          ? GameStatus.redWon
          : GameStatus.blackWon,
    );
  }

  /// Tìm nước đi gợi ý tốt nhất cho người chơi.
  static Future<GameState> fetchHint({
    required XiangqiEngine engine,
    required GameState currentState,
  }) async {
    if (currentState.isMysteryMode) {
      final mysteryHint = await MysteryAiEngine.findBestMove(
        board: currentState.board,
        side: currentState.currentTurn,
        difficulty: AiDifficulty.master,
        fenHistory: currentState.fenHistory,
      );

      if (mysteryHint != null) {
        final validTargets = MoveValidator.getValidMoves(
          currentState.board,
          mysteryHint.from,
        );
        return currentState.copyWith(
          isAiThinking: false,
          hintMove: () => mysteryHint,
          selectedIndex: () => mysteryHint.from,
          validMoves: validTargets,
        );
      }
      return currentState.copyWith(isAiThinking: false);
    }

    final suggestedMove = await engine.getBestMove(
      currentState.fenHistory.last,
      AiDifficulty.master,
      fenHistory: currentState.fenHistory,
    );

    if (suggestedMove != null) {
      final validTargets = MoveValidator.getValidMoves(
        currentState.board,
        suggestedMove.from,
      );
      return currentState.copyWith(
        isAiThinking: false,
        hintMove: () => suggestedMove,
        selectedIndex: () => suggestedMove.from,
        validMoves: validTargets,
      );
    }

    return currentState.copyWith(isAiThinking: false);
  }
}
