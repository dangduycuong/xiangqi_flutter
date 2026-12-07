class StringsZhHans {
  static const String appTitle = '中国象棋';
  static const String redSide = '红方';
  static const String blackSide = '黑方';

  static String rankName(int skillLevel) => switch (skillLevel) {
    1 => '初学乍练',
    5 => '业余棋手',
    10 => '地方棋王',
    15 => '象棋大师',
    _ => '特级大师',
  };

  static String aiThinking(int skillLevel) => '${rankName(skillLevel)}思考中...';

  static const String youWon = '胜利（绝杀）！';
  static const String aiWon = '失败（被绝杀）！';
  static String yourTurn(String side) => '轮到你走 ($side)';
  static String aiTurn(String side) => '电脑回合 ($side)';
  static String forcingAiMove(String side) => '指定电脑走棋 ($side)';

  static const String undo = '悔棋';
  static const String forceMove = '变招';
  static const String cancelForce = '取消';
  static const String hint = '提示';
  static const String newGame = '新局';
  static const String newGameSetup = '新局设置';
  static const String gameModeLabel = '1. 对战模式：';
  static const String vsAiMode = '人机对战';
  static const String twoPlayersMode = '双人对战';
  static const String chooseColorLabel = '2. 选择执棋颜色：';
  static const String firstTurnLabel = '3. 谁先走棋：';
  static const String playerFirst = '玩家先走';
  static const String aiFirst = '电脑先走';
  static const String timeLimitLabel = '局时设置：';
  static const String unlimitedTime = '不限时';
  static const String cancel = '取消';
  static const String start = '开始';

  static String difficultyNameOnly(int skillLevel) => switch (skillLevel) {
    1 => '一级：初学乍练',
    5 => '二级：业余棋手',
    10 => '三级：地方棋王',
    15 => '四级：象棋大师',
    _ => '五级：特级大师',
  };

  static const String endgamePuzzles = '残局闯关';
  static const String puzzleEasy = '入门';
  static const String puzzleMedium = '进阶';
  static const String puzzleHard = '江湖名局';
  static const String puzzleSolved = '破局成功！';
  static const String nextPuzzle = '下一关';
  static const String customBoardEditor = '自定义摆棋';
  static const String myCustomPuzzles = '我的残局';
  static const String clearBoard = '清空';
  static const String resetBoard = '初始阵型';
  static const String savePuzzle = '保存残局';
  static const String playNow = '立即挑战';
  static const String puzzleNameHint = '输入残局名称...';
  static const String missingGeneralsError = '棋盘上必须同时有红帅和黑将！';
  static const String noCustomPuzzlesYet = '暂无自定义残局，点击“自定义摆棋”创建！';
  static const String checkAlert = '将军！';
  static String puzzleMovesProgress(int maxMoves, int left) =>
      '$maxMoves 步内绝杀 • 剩余: $left';
  static const String outOfMovesDefeat = '步数用尽（挑战失败）！';
}
