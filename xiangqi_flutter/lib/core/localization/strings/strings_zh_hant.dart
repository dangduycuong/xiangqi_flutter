class StringsZhHant {
  static const String appTitle = '中國象棋';
  static const String redSide = '紅方';
  static const String blackSide = '黑方';

  static String rankName(int skillLevel) => switch (skillLevel) {
    1 => '初學乍練',
    5 => '業餘棋手',
    10 => '地方棋王',
    15 => '象棋大師',
    _ => '特級大師',
  };

  static String aiThinking(int skillLevel) => '${rankName(skillLevel)}思考中...';

  static const String youWon = '勝利（絕殺）！';
  static const String aiWon = '失敗（被絕殺）！';
  static String yourTurn(String side) => '輪到你走 ($side)';
  static String aiTurn(String side) => '電腦回合 ($side)';
  static String forcingAiMove(String side) => '指定電腦走棋 ($side)';

  static const String undo = '悔棋';
  static const String forceMove = '變招';
  static const String cancelForce = '取消';
  static const String hint = '提示';
  static const String newGame = '新局';
  static const String newGameSetup = '新局設置';
  static const String gameModeLabel = '1. 對戰模式：';
  static const String vsAiMode = '人機對戰';
  static const String twoPlayersMode = '雙人對戰';
  static const String chooseColorLabel = '2. 選擇執棋顏色：';
  static const String firstTurnLabel = '3. 誰先走棋：';
  static const String playerFirst = '玩家先走';
  static const String aiFirst = '電腦先走';
  static const String timeLimitLabel = '局時設置：';
  static const String unlimitedTime = '不限時';
  static const String cancel = '取消';
  static const String start = '開始';

  static String difficultyNameOnly(int skillLevel) => switch (skillLevel) {
    1 => '一級：初學乍練',
    5 => '二級：業餘棋手',
    10 => '三級：地方棋王',
    15 => '四級：象棋大師',
    _ => '五級：特級大師',
  };

  static const String endgamePuzzles = '殘局闖關';
  static const String puzzleEasy = '入門';
  static const String puzzleMedium = '進階';
  static const String puzzleHard = '江湖名局';
  static const String puzzleSolved = '破局成功！';
  static const String nextPuzzle = '下一關';
  static const String customBoardEditor = '自定義擺棋';
  static const String myCustomPuzzles = '我的殘局';
  static const String clearBoard = '清空';
  static const String resetBoard = '初始陣型';
  static const String savePuzzle = '保存殘局';
  static const String playNow = '立即挑戰';
  static const String puzzleNameHint = '輸入殘局名稱...';
  static const String missingGeneralsError = '棋盤上必須同時有紅帥和黑將！';
  static const String noCustomPuzzlesYet = '暫無自定義殘局，點擊「自定義擺棋」創建！';
  static const String checkAlert = '將軍！';
  static String puzzleMovesProgress(int maxMoves, int left) =>
      '$maxMoves 步內絕殺 • 剩餘: $left';
  static const String outOfMovesDefeat = '步數用盡（挑戰失敗）！';
}
