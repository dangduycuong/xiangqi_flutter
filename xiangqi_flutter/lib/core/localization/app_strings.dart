import 'package:xiangqi_flutter/core/localization/app_language.dart';
import 'package:xiangqi_flutter/core/localization/strings/strings_en.dart';
import 'package:xiangqi_flutter/core/localization/strings/strings_ja.dart';
import 'package:xiangqi_flutter/core/localization/strings/strings_ko.dart';
import 'package:xiangqi_flutter/core/localization/strings/strings_vi.dart';
import 'package:xiangqi_flutter/core/localization/strings/strings_zh_hans.dart';
import 'package:xiangqi_flutter/core/localization/strings/strings_zh_hant.dart';

export 'package:xiangqi_flutter/core/localization/app_language.dart';

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  String _pick(
    String vi,
    String en,
    String zhHans,
    String zhHant,
    String ja,
    String ko,
  ) => switch (lang) {
    AppLanguage.vi => vi,
    AppLanguage.en => en,
    AppLanguage.zhHans => zhHans,
    AppLanguage.zhHant => zhHant,
    AppLanguage.ja => ja,
    AppLanguage.ko => ko,
  };

  String get appTitle => _pick(
    StringsVi.appTitle,
    StringsEn.appTitle,
    StringsZhHans.appTitle,
    StringsZhHant.appTitle,
    StringsJa.appTitle,
    StringsKo.appTitle,
  );

  String get redSide => _pick(
    StringsVi.redSide,
    StringsEn.redSide,
    StringsZhHans.redSide,
    StringsZhHant.redSide,
    StringsJa.redSide,
    StringsKo.redSide,
  );

  String get blackSide => _pick(
    StringsVi.blackSide,
    StringsEn.blackSide,
    StringsZhHans.blackSide,
    StringsZhHant.blackSide,
    StringsJa.blackSide,
    StringsKo.blackSide,
  );

  String aiThinking(int skillLevel) => _pick(
    StringsVi.aiThinking(skillLevel),
    StringsEn.aiThinking(skillLevel),
    StringsZhHans.aiThinking(skillLevel),
    StringsZhHant.aiThinking(skillLevel),
    StringsJa.aiThinking(skillLevel),
    StringsKo.aiThinking(skillLevel),
  );

  String get youWon => _pick(
    StringsVi.youWon,
    StringsEn.youWon,
    StringsZhHans.youWon,
    StringsZhHant.youWon,
    StringsJa.youWon,
    StringsKo.youWon,
  );

  String get aiWon => _pick(
    StringsVi.aiWon,
    StringsEn.aiWon,
    StringsZhHans.aiWon,
    StringsZhHant.aiWon,
    StringsJa.aiWon,
    StringsKo.aiWon,
  );

  String yourTurn(String side) => _pick(
    StringsVi.yourTurn(side),
    StringsEn.yourTurn(side),
    StringsZhHans.yourTurn(side),
    StringsZhHant.yourTurn(side),
    StringsJa.yourTurn(side),
    StringsKo.yourTurn(side),
  );

  String aiTurn(String side) => _pick(
    StringsVi.aiTurn(side),
    StringsEn.aiTurn(side),
    StringsZhHans.aiTurn(side),
    StringsZhHant.aiTurn(side),
    StringsJa.aiTurn(side),
    StringsKo.aiTurn(side),
  );

  String forcingAiMove(String side) => _pick(
    StringsVi.forcingAiMove(side),
    StringsEn.forcingAiMove(side),
    StringsZhHans.forcingAiMove(side),
    StringsZhHant.forcingAiMove(side),
    StringsJa.forcingAiMove(side),
    StringsKo.forcingAiMove(side),
  );

  String get undo => _pick(
    StringsVi.undo,
    StringsEn.undo,
    StringsZhHans.undo,
    StringsZhHant.undo,
    StringsJa.undo,
    StringsKo.undo,
  );

  String get forceMove => _pick(
    StringsVi.forceMove,
    StringsEn.forceMove,
    StringsZhHans.forceMove,
    StringsZhHant.forceMove,
    StringsJa.forceMove,
    StringsKo.forceMove,
  );

  String get cancelForce => _pick(
    StringsVi.cancelForce,
    StringsEn.cancelForce,
    StringsZhHans.cancelForce,
    StringsZhHant.cancelForce,
    StringsJa.cancelForce,
    StringsKo.cancelForce,
  );

  String get hint => _pick(
    StringsVi.hint,
    StringsEn.hint,
    StringsZhHans.hint,
    StringsZhHant.hint,
    StringsJa.hint,
    StringsKo.hint,
  );

  String get newGame => _pick(
    StringsVi.newGame,
    StringsEn.newGame,
    StringsZhHans.newGame,
    StringsZhHant.newGame,
    StringsJa.newGame,
    StringsKo.newGame,
  );

  String get newGameSetup => _pick(
    StringsVi.newGameSetup,
    StringsEn.newGameSetup,
    StringsZhHans.newGameSetup,
    StringsZhHant.newGameSetup,
    StringsJa.newGameSetup,
    StringsKo.newGameSetup,
  );

  String get gameModeLabel => _pick(
    StringsVi.gameModeLabel,
    StringsEn.gameModeLabel,
    StringsZhHans.gameModeLabel,
    StringsZhHant.gameModeLabel,
    StringsJa.gameModeLabel,
    StringsKo.gameModeLabel,
  );

  String get vsAiMode => _pick(
    StringsVi.vsAiMode,
    StringsEn.vsAiMode,
    StringsZhHans.vsAiMode,
    StringsZhHant.vsAiMode,
    StringsJa.vsAiMode,
    StringsKo.vsAiMode,
  );

  String get twoPlayersMode => _pick(
    StringsVi.twoPlayersMode,
    StringsEn.twoPlayersMode,
    StringsZhHans.twoPlayersMode,
    StringsZhHant.twoPlayersMode,
    StringsJa.twoPlayersMode,
    StringsKo.twoPlayersMode,
  );

  String get chooseColorLabel => _pick(
    StringsVi.chooseColorLabel,
    StringsEn.chooseColorLabel,
    StringsZhHans.chooseColorLabel,
    StringsZhHant.chooseColorLabel,
    StringsJa.chooseColorLabel,
    StringsKo.chooseColorLabel,
  );

  String get firstTurnLabel => _pick(
    StringsVi.firstTurnLabel,
    StringsEn.firstTurnLabel,
    StringsZhHans.firstTurnLabel,
    StringsZhHant.firstTurnLabel,
    StringsJa.firstTurnLabel,
    StringsKo.firstTurnLabel,
  );

  String get playerFirst => _pick(
    StringsVi.playerFirst,
    StringsEn.playerFirst,
    StringsZhHans.playerFirst,
    StringsZhHant.playerFirst,
    StringsJa.playerFirst,
    StringsKo.playerFirst,
  );

  String get aiFirst => _pick(
    StringsVi.aiFirst,
    StringsEn.aiFirst,
    StringsZhHans.aiFirst,
    StringsZhHant.aiFirst,
    StringsJa.aiFirst,
    StringsKo.aiFirst,
  );

  String get timeLimitLabel => _pick(
    StringsVi.timeLimitLabel,
    StringsEn.timeLimitLabel,
    StringsZhHans.timeLimitLabel,
    StringsZhHant.timeLimitLabel,
    StringsJa.timeLimitLabel,
    StringsKo.timeLimitLabel,
  );

  String get unlimitedTime => _pick(
    StringsVi.unlimitedTime,
    StringsEn.unlimitedTime,
    StringsZhHans.unlimitedTime,
    StringsZhHant.unlimitedTime,
    StringsJa.unlimitedTime,
    StringsKo.unlimitedTime,
  );

  String get cancel => _pick(
    StringsVi.cancel,
    StringsEn.cancel,
    StringsZhHans.cancel,
    StringsZhHant.cancel,
    StringsJa.cancel,
    StringsKo.cancel,
  );

  String get start => _pick(
    StringsVi.start,
    StringsEn.start,
    StringsZhHans.start,
    StringsZhHant.start,
    StringsJa.start,
    StringsKo.start,
  );

  String difficultyStars(int skillLevel) => switch (skillLevel) {
    1 => '★☆☆☆☆',
    5 => '★★☆☆☆',
    10 => '★★★☆☆',
    15 => '★★★★☆',
    _ => '★★★★★',
  };

  String difficultyNameOnly(int skillLevel) => _pick(
    StringsVi.difficultyNameOnly(skillLevel),
    StringsEn.difficultyNameOnly(skillLevel),
    StringsZhHans.difficultyNameOnly(skillLevel),
    StringsZhHant.difficultyNameOnly(skillLevel),
    StringsJa.difficultyNameOnly(skillLevel),
    StringsKo.difficultyNameOnly(skillLevel),
  );

  String difficultyLabel(int skillLevel) =>
      '${difficultyNameOnly(skillLevel)}  ${difficultyStars(skillLevel)}';
  String get endgamePuzzles => _pick(
    StringsVi.endgamePuzzles,
    StringsEn.endgamePuzzles,
    StringsZhHans.endgamePuzzles,
    StringsZhHant.endgamePuzzles,
    StringsJa.endgamePuzzles,
    StringsKo.endgamePuzzles,
  );

  String get puzzleEasy => _pick(
    StringsVi.puzzleEasy,
    StringsEn.puzzleEasy,
    StringsZhHans.puzzleEasy,
    StringsZhHant.puzzleEasy,
    StringsJa.puzzleEasy,
    StringsKo.puzzleEasy,
  );

  String get puzzleMedium => _pick(
    StringsVi.puzzleMedium,
    StringsEn.puzzleMedium,
    StringsZhHans.puzzleMedium,
    StringsZhHant.puzzleMedium,
    StringsJa.puzzleMedium,
    StringsKo.puzzleMedium,
  );

  String get puzzleHard => _pick(
    StringsVi.puzzleHard,
    StringsEn.puzzleHard,
    StringsZhHans.puzzleHard,
    StringsZhHant.puzzleHard,
    StringsJa.puzzleHard,
    StringsKo.puzzleHard,
  );

  String get puzzleSolved => _pick(
    StringsVi.puzzleSolved,
    StringsEn.puzzleSolved,
    StringsZhHans.puzzleSolved,
    StringsZhHant.puzzleSolved,
    StringsJa.puzzleSolved,
    StringsKo.puzzleSolved,
  );

  String get nextPuzzle => _pick(
    StringsVi.nextPuzzle,
    StringsEn.nextPuzzle,
    StringsZhHans.nextPuzzle,
    StringsZhHant.nextPuzzle,
    StringsJa.nextPuzzle,
    StringsKo.nextPuzzle,
  );

  String get customBoardEditor => _pick(
    StringsVi.customBoardEditor,
    StringsEn.customBoardEditor,
    StringsZhHans.customBoardEditor,
    StringsZhHant.customBoardEditor,
    StringsJa.customBoardEditor,
    StringsKo.customBoardEditor,
  );

  String get myCustomPuzzles => _pick(
    StringsVi.myCustomPuzzles,
    StringsEn.myCustomPuzzles,
    StringsZhHans.myCustomPuzzles,
    StringsZhHant.myCustomPuzzles,
    StringsJa.myCustomPuzzles,
    StringsKo.myCustomPuzzles,
  );

  String get clearBoard => _pick(
    StringsVi.clearBoard,
    StringsEn.clearBoard,
    StringsZhHans.clearBoard,
    StringsZhHant.clearBoard,
    StringsJa.clearBoard,
    StringsKo.clearBoard,
  );

  String get resetBoard => _pick(
    StringsVi.resetBoard,
    StringsEn.resetBoard,
    StringsZhHans.resetBoard,
    StringsZhHant.resetBoard,
    StringsJa.resetBoard,
    StringsKo.resetBoard,
  );

  String get savePuzzle => _pick(
    StringsVi.savePuzzle,
    StringsEn.savePuzzle,
    StringsZhHans.savePuzzle,
    StringsZhHant.savePuzzle,
    StringsJa.savePuzzle,
    StringsKo.savePuzzle,
  );

  String get playNow => _pick(
    StringsVi.playNow,
    StringsEn.playNow,
    StringsZhHans.playNow,
    StringsZhHant.playNow,
    StringsJa.playNow,
    StringsKo.playNow,
  );

  String get puzzleNameHint => _pick(
    StringsVi.puzzleNameHint,
    StringsEn.puzzleNameHint,
    StringsZhHans.puzzleNameHint,
    StringsZhHant.puzzleNameHint,
    StringsJa.puzzleNameHint,
    StringsKo.puzzleNameHint,
  );

  String get missingGeneralsError => _pick(
    StringsVi.missingGeneralsError,
    StringsEn.missingGeneralsError,
    StringsZhHans.missingGeneralsError,
    StringsZhHant.missingGeneralsError,
    StringsJa.missingGeneralsError,
    StringsKo.missingGeneralsError,
  );

  String get noCustomPuzzlesYet => _pick(
    StringsVi.noCustomPuzzlesYet,
    StringsEn.noCustomPuzzlesYet,
    StringsZhHans.noCustomPuzzlesYet,
    StringsZhHant.noCustomPuzzlesYet,
    StringsJa.noCustomPuzzlesYet,
    StringsKo.noCustomPuzzlesYet,
  );

  String get checkAlert => _pick(
    StringsVi.checkAlert,
    StringsEn.checkAlert,
    StringsZhHans.checkAlert,
    StringsZhHant.checkAlert,
    StringsJa.checkAlert,
    StringsKo.checkAlert,
  );

  String puzzleMovesProgress(int maxMoves, int left) => _pick(
    StringsVi.puzzleMovesProgress(maxMoves, left),
    StringsEn.puzzleMovesProgress(maxMoves, left),
    StringsZhHans.puzzleMovesProgress(maxMoves, left),
    StringsZhHant.puzzleMovesProgress(maxMoves, left),
    StringsJa.puzzleMovesProgress(maxMoves, left),
    StringsKo.puzzleMovesProgress(maxMoves, left),
  );

  String get outOfMovesDefeat => _pick(
    StringsVi.outOfMovesDefeat,
    StringsEn.outOfMovesDefeat,
    StringsZhHans.outOfMovesDefeat,
    StringsZhHant.outOfMovesDefeat,
    StringsJa.outOfMovesDefeat,
    StringsKo.outOfMovesDefeat,
  );
}
