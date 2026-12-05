enum AppLanguage {
  vi(code: 'vi', label: 'Tiếng Việt', flag: '🇻🇳'),
  en(code: 'en', label: 'English', flag: '🇺🇸'),
  zhHans(code: 'zh_Hans', label: '简体中文', flag: '🇨🇳'),
  zhHant(code: 'zh_Hant', label: '繁體中文', flag: '🇹🇼');

  final String code;
  final String label;
  final String flag;

  const AppLanguage({
    required this.code,
    required this.label,
    required this.flag,
  });
}

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  String get appTitle => switch (lang) {
    AppLanguage.vi => 'Cờ Tướng',
    AppLanguage.en => 'Xiangqi Master',
    AppLanguage.zhHans => '中国象棋',
    AppLanguage.zhHant => '中國象棋',
  };

  String get redSide => switch (lang) {
    AppLanguage.vi => 'Quân Đỏ',
    AppLanguage.en => 'Red',
    AppLanguage.zhHans => '红方',
    AppLanguage.zhHant => '紅方',
  };

  String get blackSide => switch (lang) {
    AppLanguage.vi => 'Quân Đen',
    AppLanguage.en => 'Black',
    AppLanguage.zhHans => '黑方',
    AppLanguage.zhHant => '黑方',
  };

  String aiThinking(int skillLevel) {
    final rankName = switch ((lang, skillLevel)) {
      (AppLanguage.vi, 1) => 'Nhập môn',
      (AppLanguage.vi, 5) => 'Kỳ sĩ',
      (AppLanguage.vi, 10) => 'Kỳ thủ',
      (AppLanguage.vi, 15) => 'Đại sư',
      (AppLanguage.vi, _) => 'Kỳ vương',

      (AppLanguage.en, 1) => 'Novice',
      (AppLanguage.en, 5) => 'Amateur',
      (AppLanguage.en, 10) => 'Club Player',
      (AppLanguage.en, 15) => 'Grandmaster',
      (AppLanguage.en, _) => 'Xiangqi King',

      (AppLanguage.zhHans, 1) => '初学乍练',
      (AppLanguage.zhHans, 5) => '业余棋手',
      (AppLanguage.zhHans, 10) => '地方棋王',
      (AppLanguage.zhHans, 15) => '象棋大师',
      (AppLanguage.zhHans, _) => '特级大师',

      (AppLanguage.zhHant, 1) => '初學乍練',
      (AppLanguage.zhHant, 5) => '業餘棋手',
      (AppLanguage.zhHant, 10) => '地方棋王',
      (AppLanguage.zhHant, 15) => '象棋大師',
      (AppLanguage.zhHant, _) => '特級大師',
    };

    return switch (lang) {
      AppLanguage.vi => '$rankName đang tính...',
      AppLanguage.en => '$rankName is thinking...',
      AppLanguage.zhHans => '$rankName思考中...',
      AppLanguage.zhHant => '$rankName思考中...',
    };
  }

  String get youWon => switch (lang) {
    AppLanguage.vi => 'CHIẾN THẮNG (CHIẾU BÍ)!',
    AppLanguage.en => 'VICTORY (CHECKMATE)!',
    AppLanguage.zhHans => '胜利（绝杀）！',
    AppLanguage.zhHant => '勝利（絕殺）！',
  };

  String get aiWon => switch (lang) {
    AppLanguage.vi => 'THẤT BẠI (CHIẾU BÍ)!',
    AppLanguage.en => 'DEFEAT (CHECKMATE)!',
    AppLanguage.zhHans => '失败（被绝杀）！',
    AppLanguage.zhHant => '失敗（被絕殺）！',
  };

  String yourTurn(String side) => switch (lang) {
    AppLanguage.vi => 'Lượt của bạn ($side)',
    AppLanguage.en => 'Your Turn ($side)',
    AppLanguage.zhHans => '轮到你走 ($side)',
    AppLanguage.zhHant => '輪到你走 ($side)',
  };

  String aiTurn(String side) => switch (lang) {
    AppLanguage.vi => 'Lượt của Máy ($side)',
    AppLanguage.en => 'AI Turn ($side)',
    AppLanguage.zhHans => '电脑回合 ($side)',
    AppLanguage.zhHant => '電腦回合 ($side)',
  };

  String forcingAiMove(String side) => switch (lang) {
    AppLanguage.vi => 'ÉP NƯỚC MÁY ($side)',
    AppLanguage.en => 'FORCE AI MOVE ($side)',
    AppLanguage.zhHans => '指定电脑走棋 ($side)',
    AppLanguage.zhHant => '指定電腦走棋 ($side)',
  };

  String get undo => switch (lang) {
    AppLanguage.vi => 'Đi lại',
    AppLanguage.en => 'Undo',
    AppLanguage.zhHans => '悔棋',
    AppLanguage.zhHant => '悔棋',
  };

  String get forceMove => switch (lang) {
    AppLanguage.vi => 'Ép nước',
    AppLanguage.en => 'Force',
    AppLanguage.zhHans => '变招',
    AppLanguage.zhHant => '變招',
  };

  String get cancelForce => switch (lang) {
    AppLanguage.vi => 'Hủy ép',
    AppLanguage.en => 'Cancel',
    AppLanguage.zhHans => '取消',
    AppLanguage.zhHant => '取消',
  };

  String get hint => switch (lang) {
    AppLanguage.vi => 'Gợi ý',
    AppLanguage.en => 'Hint',
    AppLanguage.zhHans => '提示',
    AppLanguage.zhHant => '提示',
  };

  String get newGame => switch (lang) {
    AppLanguage.vi => 'Ván mới',
    AppLanguage.en => 'New Game',
    AppLanguage.zhHans => '新局',
    AppLanguage.zhHant => '新局',
  };

  String get newGameSetup => switch (lang) {
    AppLanguage.vi => 'Thiết lập ván mới',
    AppLanguage.en => 'New Game Setup',
    AppLanguage.zhHans => '新局设置',
    AppLanguage.zhHant => '新局設置',
  };

  String get gameModeLabel => switch (lang) {
    AppLanguage.vi => '1. Chế độ chơi:',
    AppLanguage.en => '1. Game Mode:',
    AppLanguage.zhHans => '1. 对战模式：',
    AppLanguage.zhHant => '1. 對戰模式：',
  };

  String get vsAiMode => switch (lang) {
    AppLanguage.vi => 'Đấu với Máy',
    AppLanguage.en => 'Vs AI',
    AppLanguage.zhHans => '人机对战',
    AppLanguage.zhHant => '人機對戰',
  };

  String get twoPlayersMode => switch (lang) {
    AppLanguage.vi => '2 Người chơi',
    AppLanguage.en => '2 Players',
    AppLanguage.zhHans => '双人对战',
    AppLanguage.zhHant => '雙人對戰',
  };

  String get chooseColorLabel => switch (lang) {
    AppLanguage.vi => '2. Bạn cầm quân màu gì?',
    AppLanguage.en => '2. Choose your side:',
    AppLanguage.zhHans => '2. 选择执棋颜色：',
    AppLanguage.zhHant => '2. 選擇執棋顏色：',
  };

  String get firstTurnLabel => switch (lang) {
    AppLanguage.vi => '3. Thỏa thuận ai đi trước?',
    AppLanguage.en => '3. Who moves first?',
    AppLanguage.zhHans => '3. 谁先走棋：',
    AppLanguage.zhHant => '3. 誰先走棋：',
  };

  String get playerFirst => switch (lang) {
    AppLanguage.vi => 'Bạn đi trước',
    AppLanguage.en => 'You First',
    AppLanguage.zhHans => '玩家先走',
    AppLanguage.zhHant => '玩家先走',
  };

  String get aiFirst => switch (lang) {
    AppLanguage.vi => 'Máy đi trước',
    AppLanguage.en => 'AI First',
    AppLanguage.zhHans => '电脑先走',
    AppLanguage.zhHant => '電腦先走',
  };

  String get timeLimitLabel => switch (lang) {
    AppLanguage.vi => 'Thời gian mỗi bên:',
    AppLanguage.en => 'Time Control:',
    AppLanguage.zhHans => '局时设置：',
    AppLanguage.zhHant => '局時設置：',
  };

  String get unlimitedTime => switch (lang) {
    AppLanguage.vi => 'Không giới hạn',
    AppLanguage.en => 'Unlimited',
    AppLanguage.zhHans => '不限时',
    AppLanguage.zhHant => '不限時',
  };

  String get cancel => switch (lang) {
    AppLanguage.vi => 'Hủy',
    AppLanguage.en => 'Cancel',
    AppLanguage.zhHans => '取消',
    AppLanguage.zhHant => '取消',
  };

  String get start => switch (lang) {
    AppLanguage.vi => 'Bắt đầu',
    AppLanguage.en => 'Start',
    AppLanguage.zhHans => '开始',
    AppLanguage.zhHant => '開始',
  };

  String difficultyLabel(int skillLevel) {
    final stars = switch (skillLevel) {
      1 => '★☆☆☆☆',
      5 => '★★☆☆☆',
      10 => '★★★☆☆',
      15 => '★★★★☆',
      _ => '★★★★★',
    };

    final label = switch ((lang, skillLevel)) {
      (AppLanguage.vi, 1) => 'Cấp 1: Nhập môn',
      (AppLanguage.vi, 5) => 'Cấp 2: Kỳ sĩ',
      (AppLanguage.vi, 10) => 'Cấp 3: Kỳ thủ',
      (AppLanguage.vi, 15) => 'Cấp 4: Đại sư',
      (AppLanguage.vi, _) => 'Cấp 5: Kỳ vương',

      (AppLanguage.en, 1) => 'Lv.1: Novice',
      (AppLanguage.en, 5) => 'Lv.2: Amateur',
      (AppLanguage.en, 10) => 'Lv.3: Club Player',
      (AppLanguage.en, 15) => 'Lv.4: Grandmaster',
      (AppLanguage.en, _) => 'Lv.5: Xiangqi King',

      (AppLanguage.zhHans, 1) => '一级：初学乍练',
      (AppLanguage.zhHans, 5) => '二级：业余棋手',
      (AppLanguage.zhHans, 10) => '三级：地方棋王',
      (AppLanguage.zhHans, 15) => '四级：象棋大师',
      (AppLanguage.zhHans, _) => '五级：特级大师',

      (AppLanguage.zhHant, 1) => '一級：初學乍練',
      (AppLanguage.zhHant, 5) => '二級：業餘棋手',
      (AppLanguage.zhHant, 10) => '三級：地方棋王',
      (AppLanguage.zhHant, 15) => '四級：象棋大師',
      (AppLanguage.zhHant, _) => '五級：特級大師',
    };

    return '$label  $stars';
  }

  String get endgamePuzzles => switch (lang) {
    AppLanguage.vi => 'Kho Cờ Thế',
    AppLanguage.en => 'Endgame Puzzles',
    AppLanguage.zhHans => '残局闯关',
    AppLanguage.zhHant => '殘局闖關',
  };

  String get puzzleEasy => switch (lang) {
    AppLanguage.vi => 'Cơ bản',
    AppLanguage.en => 'Basic',
    AppLanguage.zhHans => '入门',
    AppLanguage.zhHant => '入門',
  };

  String get puzzleMedium => switch (lang) {
    AppLanguage.vi => 'Trung cấp',
    AppLanguage.en => 'Intermediate',
    AppLanguage.zhHans => '进阶',
    AppLanguage.zhHant => '進階',
  };

  String get puzzleHard => switch (lang) {
    AppLanguage.vi => 'Cao cấp',
    AppLanguage.en => 'Master',
    AppLanguage.zhHans => '江湖名局',
    AppLanguage.zhHant => '江湖名局',
  };

  String get puzzleSolved => switch (lang) {
    AppLanguage.vi => 'GIẢI THẾ THÀNH CÔNG!',
    AppLanguage.en => 'PUZZLE SOLVED!',
    AppLanguage.zhHans => '破局成功！',
    AppLanguage.zhHant => '破局成功！',
  };

  String get nextPuzzle => switch (lang) {
    AppLanguage.vi => 'Thế tiếp theo',
    AppLanguage.en => 'Next Puzzle',
    AppLanguage.zhHans => '下一关',
    AppLanguage.zhHant => '下一關',
  };
  String get customBoardEditor => switch (lang) {
    AppLanguage.vi => 'Xếp bàn cờ',
    AppLanguage.en => 'Board Editor',
    AppLanguage.zhHans => '自定义摆棋',
    AppLanguage.zhHant => '自定義擺棋',
  };

  String get myCustomPuzzles => switch (lang) {
    AppLanguage.vi => 'Thế cờ của tôi',
    AppLanguage.en => 'My Puzzles',
    AppLanguage.zhHans => '我的残局',
    AppLanguage.zhHant => '我的殘局',
  };

  String get clearBoard => switch (lang) {
    AppLanguage.vi => 'Xóa trống',
    AppLanguage.en => 'Clear',
    AppLanguage.zhHans => '清空',
    AppLanguage.zhHant => '清空',
  };

  String get resetBoard => switch (lang) {
    AppLanguage.vi => 'Xếp đủ quân',
    AppLanguage.en => 'Full Board',
    AppLanguage.zhHans => '初始阵型',
    AppLanguage.zhHant => '初始陣型',
  };

  String get savePuzzle => switch (lang) {
    AppLanguage.vi => 'Lưu thế cờ',
    AppLanguage.en => 'Save Puzzle',
    AppLanguage.zhHans => '保存残局',
    AppLanguage.zhHant => '保存殘局',
  };

  String get playNow => switch (lang) {
    AppLanguage.vi => 'Giải ngay',
    AppLanguage.en => 'Play Now',
    AppLanguage.zhHans => '立即挑战',
    AppLanguage.zhHant => '立即挑戰',
  };

  String get puzzleNameHint => switch (lang) {
    AppLanguage.vi => 'Nhập tên thế cờ...',
    AppLanguage.en => 'Enter puzzle name...',
    AppLanguage.zhHans => '输入残局名称...',
    AppLanguage.zhHant => '輸入殘局名稱...',
  };

  String get missingGeneralsError => switch (lang) {
    AppLanguage.vi => 'Bàn cờ phải có đủ cả Tướng Đỏ và Tướng Đen!',
    AppLanguage.en => 'Both Red and Black Generals are required!',
    AppLanguage.zhHans => '棋盘上必须同时有红帅和黑将！',
    AppLanguage.zhHant => '棋盤上必須同時有紅帥和黑將！',
  };

  String get noCustomPuzzlesYet => switch (lang) {
    AppLanguage.vi => 'Chưa có thế cờ tự tạo nào. Hãy bấm "Xếp bàn cờ" để tạo!',
    AppLanguage.en =>
      'No custom puzzles yet. Tap "Board Editor" to create one!',
    AppLanguage.zhHans => '暂无自定义残局，点击“自定义摆棋”创建！',
    AppLanguage.zhHant => '暫無自定義殘局，點擊「自定義擺棋」創建！',
  };
  String get checkAlert => switch (lang) {
    AppLanguage.vi => 'CHIẾU TƯỚNG!',
    AppLanguage.en => 'CHECK!',
    AppLanguage.zhHans => '将军！',
    AppLanguage.zhHant => '將軍！',
  };
}
