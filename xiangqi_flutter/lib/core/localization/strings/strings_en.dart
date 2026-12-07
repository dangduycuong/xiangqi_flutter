class StringsEn {
  static const String appTitle = 'Xiangqi Master';
  static const String redSide = 'Red';
  static const String blackSide = 'Black';

  static String rankName(int skillLevel) => switch (skillLevel) {
    1 => 'Novice',
    5 => 'Amateur',
    10 => 'Club Player',
    15 => 'Grandmaster',
    _ => 'Xiangqi King',
  };

  static String aiThinking(int skillLevel) =>
      '${rankName(skillLevel)} is thinking...';

  static const String youWon = 'VICTORY (CHECKMATE)!';
  static const String aiWon = 'DEFEAT (CHECKMATE)!';
  static String yourTurn(String side) => 'Your Turn ($side)';
  static String aiTurn(String side) => 'AI Turn ($side)';
  static String forcingAiMove(String side) => 'FORCE AI MOVE ($side)';

  static const String undo = 'Undo';
  static const String forceMove = 'Force';
  static const String cancelForce = 'Cancel';
  static const String hint = 'Hint';
  static const String newGame = 'New Game';
  static const String newGameSetup = 'New Game Setup';
  static const String gameModeLabel = '1. Game Mode:';
  static const String vsAiMode = 'Vs AI';
  static const String twoPlayersMode = '2 Players';
  static const String chooseColorLabel = '2. Choose your side:';
  static const String firstTurnLabel = '3. Who moves first?';
  static const String playerFirst = 'You First';
  static const String aiFirst = 'AI First';
  static const String timeLimitLabel = 'Time Control:';
  static const String unlimitedTime = 'Unlimited';
  static const String cancel = 'Cancel';
  static const String start = 'Start';

  static String difficultyNameOnly(int skillLevel) => switch (skillLevel) {
    1 => 'Lv.1: Novice',
    5 => 'Lv.2: Amateur',
    10 => 'Lv.3: Club Player',
    15 => 'Lv.4: Grandmaster',
    _ => 'Lv.5: Xiangqi King',
  };

  static const String endgamePuzzles = 'Endgame Puzzles';
  static const String puzzleEasy = 'Basic';
  static const String puzzleMedium = 'Intermediate';
  static const String puzzleHard = 'Master';
  static const String puzzleSolved = 'PUZZLE SOLVED!';
  static const String nextPuzzle = 'Next Puzzle';
  static const String customBoardEditor = 'Board Editor';
  static const String myCustomPuzzles = 'My Puzzles';
  static const String clearBoard = 'Clear';
  static const String resetBoard = 'Full Board';
  static const String savePuzzle = 'Save Puzzle';
  static const String playNow = 'Play Now';
  static const String puzzleNameHint = 'Enter puzzle name...';
  static const String missingGeneralsError =
      'Both Red and Black Generals are required!';
  static const String noCustomPuzzlesYet =
      'No custom puzzles yet. Tap "Board Editor" to create one!';
  static const String checkAlert = 'CHECK!';
  static String puzzleMovesProgress(int maxMoves, int left) =>
      'Mate in $maxMoves moves • Left: $left';
  static const String outOfMovesDefeat = 'OUT OF MOVES (DEFEAT)!';
}
