class StringsJa {
  static const String appTitle = 'シャンチー (中国象棋)';
  static const String redSide = '紅 (先手)';
  static const String blackSide = '黒 (後手)';

  static String rankName(int skillLevel) => switch (skillLevel) {
    1 => '入門',
    5 => '初級者',
    10 => '中級者',
    15 => '大師',
    _ => '特級大師',
  };

  static String aiThinking(int skillLevel) => '${rankName(skillLevel)}が思考中...';

  static const String youWon = '勝利（詰み）！';
  static const String aiWon = '敗北（詰まされました）！';
  static String yourTurn(String side) => 'あなたの手番 ($side)';
  static String aiTurn(String side) => 'AIの手番 ($side)';
  static String forcingAiMove(String side) => 'AIの手を指定 ($side)';

  static const String undo = '待った';
  static const String forceMove = '手番指定';
  static const String cancelForce = '指定解除';
  static const String hint = 'ヒント';
  static const String newGame = '新規対局';
  static const String newGameSetup = '対局設定';
  static const String gameModeLabel = '1. 対局モード：';
  static const String vsAiMode = 'AI対局';
  static const String twoPlayersMode = '2人対局';
  static const String chooseColorLabel = '2. 手番の選択：';
  static const String firstTurnLabel = '3. 先手の選択：';
  static const String playerFirst = 'プレイヤー先手';
  static const String aiFirst = 'AI先手';
  static const String timeLimitLabel = '持ち時間：';
  static const String unlimitedTime = '無制限';
  static const String cancel = 'キャンセル';
  static const String start = '対局開始';

  static String difficultyNameOnly(int skillLevel) => switch (skillLevel) {
    1 => 'Lv.1：入門',
    5 => 'Lv.2：初級者',
    10 => 'Lv.3：中級者',
    15 => 'Lv.4：大師',
    _ => 'Lv.5：特級大師',
  };

  static const String endgamePuzzles = '詰将棋 (残局)';
  static const String puzzleEasy = '初級';
  static const String puzzleMedium = '中級';
  static const String puzzleHard = '上級';
  static const String puzzleSolved = '詰み達成！';
  static const String nextPuzzle = '次の問題';
  static const String customBoardEditor = '盤面編集';
  static const String myCustomPuzzles = '自作問題';
  static const String clearBoard = 'クリア';
  static const String resetBoard = '初期配置';
  static const String savePuzzle = '問題を保存';
  static const String playNow = '今すぐ挑戦';
  static const String puzzleNameHint = '問題名を入力...';
  static const String missingGeneralsError = '紅帥と黒将の両方が盤上に必要です！';
  static const String noCustomPuzzlesYet = '自作問題はまだありません。「盤面編集」から作成できます！';
  static const String checkAlert = '王手！';
  static String puzzleMovesProgress(int maxMoves, int left) =>
      '$maxMoves 手以内で詰み • 残り: $left';
  static const String outOfMovesDefeat = '規定手数オーバー（失敗）！';
}
