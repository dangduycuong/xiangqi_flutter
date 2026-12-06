enum AppLanguage {
  vi(code: 'vi', label: 'Tiếng Việt', flag: '🇻🇳'),
  en(code: 'en', label: 'English', flag: '🇺🇸'),
  zhHans(code: 'zh_Hans', label: '简体中文', flag: '🇨🇳'),
  zhHant(code: 'zh_Hant', label: '繁體中文', flag: '🇹🇼'),
  ja(code: 'ja', label: '日本語', flag: '🇯🇵'),
  ko(code: 'ko', label: '한국어', flag: '🇰🇷');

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
    AppLanguage.ja => 'シャンチー (中国象棋)',
    AppLanguage.ko => '샹치 (중국장기)',
  };

  String get redSide => switch (lang) {
    AppLanguage.vi => 'Quân Đỏ',
    AppLanguage.en => 'Red',
    AppLanguage.zhHans => '红方',
    AppLanguage.zhHant => '紅方',
    AppLanguage.ja => '紅 (先手)',
    AppLanguage.ko => '홍 (초)',
  };

  String get blackSide => switch (lang) {
    AppLanguage.vi => 'Quân Đen',
    AppLanguage.en => 'Black',
    AppLanguage.zhHans => '黑方',
    AppLanguage.zhHant => '黑方',
    AppLanguage.ja => '黒 (後手)',
    AppLanguage.ko => '흑 (한)',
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

      (AppLanguage.ja, 1) => '入門',
      (AppLanguage.ja, 5) => '初級者',
      (AppLanguage.ja, 10) => '中級者',
      (AppLanguage.ja, 15) => '大師',
      (AppLanguage.ja, _) => '特級大師',

      (AppLanguage.ko, 1) => '입문',
      (AppLanguage.ko, 5) => '초급자',
      (AppLanguage.ko, 10) => '중급자',
      (AppLanguage.ko, 15) => '대사',
      (AppLanguage.ko, _) => '특급대사',
    };

    return switch (lang) {
      AppLanguage.vi => '$rankName đang tính...',
      AppLanguage.en => '$rankName is thinking...',
      AppLanguage.zhHans => '$rankName思考中...',
      AppLanguage.zhHant => '$rankName思考中...',
      AppLanguage.ja => '$rankNameが思考中...',
      AppLanguage.ko => '$rankName 수읽기 중...',
    };
  }

  String get youWon => switch (lang) {
    AppLanguage.vi => 'CHIẾN THẮNG (CHIẾU BÍ)!',
    AppLanguage.en => 'VICTORY (CHECKMATE)!',
    AppLanguage.zhHans => '胜利（绝杀）！',
    AppLanguage.zhHant => '勝利（絕殺）！',
    AppLanguage.ja => '勝利（詰み）！',
    AppLanguage.ko => '승리 (외통수)!',
  };

  String get aiWon => switch (lang) {
    AppLanguage.vi => 'THẤT BẠI (CHIẾU BÍ)!',
    AppLanguage.en => 'DEFEAT (CHECKMATE)!',
    AppLanguage.zhHans => '失败（被绝杀）！',
    AppLanguage.zhHant => '失敗（被絕殺）！',
    AppLanguage.ja => '敗北（詰まされました）！',
    AppLanguage.ko => '패배 (외통수)!',
  };

  String yourTurn(String side) => switch (lang) {
    AppLanguage.vi => 'Lượt của bạn ($side)',
    AppLanguage.en => 'Your Turn ($side)',
    AppLanguage.zhHans => '轮到你走 ($side)',
    AppLanguage.zhHant => '輪到你走 ($side)',
    AppLanguage.ja => 'あなたの手番 ($side)',
    AppLanguage.ko => '당신의 차례 ($side)',
  };

  String aiTurn(String side) => switch (lang) {
    AppLanguage.vi => 'Lượt của Máy ($side)',
    AppLanguage.en => 'AI Turn ($side)',
    AppLanguage.zhHans => '电脑回合 ($side)',
    AppLanguage.zhHant => '電腦回合 ($side)',
    AppLanguage.ja => 'AIの手番 ($side)',
    AppLanguage.ko => 'AI 차례 ($side)',
  };

  String forcingAiMove(String side) => switch (lang) {
    AppLanguage.vi => 'ÉP NƯỚC MÁY ($side)',
    AppLanguage.en => 'FORCE AI MOVE ($side)',
    AppLanguage.zhHans => '指定电脑走棋 ($side)',
    AppLanguage.zhHant => '指定電腦走棋 ($side)',
    AppLanguage.ja => 'AIの手を指定 ($side)',
    AppLanguage.ko => 'AI 수 지정 ($side)',
  };

  String get undo => switch (lang) {
    AppLanguage.vi => 'Đi lại',
    AppLanguage.en => 'Undo',
    AppLanguage.zhHans => '悔棋',
    AppLanguage.zhHant => '悔棋',
    AppLanguage.ja => '待った',
    AppLanguage.ko => '무르기',
  };

  String get forceMove => switch (lang) {
    AppLanguage.vi => 'Ép nước',
    AppLanguage.en => 'Force',
    AppLanguage.zhHans => '变招',
    AppLanguage.zhHant => '變招',
    AppLanguage.ja => '手番指定',
    AppLanguage.ko => '수 지정',
  };

  String get cancelForce => switch (lang) {
    AppLanguage.vi => 'Hủy ép',
    AppLanguage.en => 'Cancel',
    AppLanguage.zhHans => '取消',
    AppLanguage.zhHant => '取消',
    AppLanguage.ja => '指定解除',
    AppLanguage.ko => '지정 취소',
  };

  String get hint => switch (lang) {
    AppLanguage.vi => 'Gợi ý',
    AppLanguage.en => 'Hint',
    AppLanguage.zhHans => '提示',
    AppLanguage.zhHant => '提示',
    AppLanguage.ja => 'ヒント',
    AppLanguage.ko => '힌트',
  };

  String get newGame => switch (lang) {
    AppLanguage.vi => 'Ván mới',
    AppLanguage.en => 'New Game',
    AppLanguage.zhHans => '新局',
    AppLanguage.zhHant => '新局',
    AppLanguage.ja => '新規対局',
    AppLanguage.ko => '새 대국',
  };

  String get newGameSetup => switch (lang) {
    AppLanguage.vi => 'Thiết lập ván mới',
    AppLanguage.en => 'New Game Setup',
    AppLanguage.zhHans => '新局设置',
    AppLanguage.zhHant => '新局設置',
    AppLanguage.ja => '対局設定',
    AppLanguage.ko => '새 대국 설정',
  };

  String get gameModeLabel => switch (lang) {
    AppLanguage.vi => '1. Chế độ chơi:',
    AppLanguage.en => '1. Game Mode:',
    AppLanguage.zhHans => '1. 对战模式：',
    AppLanguage.zhHant => '1. 對戰模式：',
    AppLanguage.ja => '1. 対局モード：',
    AppLanguage.ko => '1. 대국 모드:',
  };

  String get vsAiMode => switch (lang) {
    AppLanguage.vi => 'Đấu với Máy',
    AppLanguage.en => 'Vs AI',
    AppLanguage.zhHans => '人机对战',
    AppLanguage.zhHant => '人機對戰',
    AppLanguage.ja => 'AI対局',
    AppLanguage.ko => 'AI 대국',
  };

  String get twoPlayersMode => switch (lang) {
    AppLanguage.vi => '2 Người chơi',
    AppLanguage.en => '2 Players',
    AppLanguage.zhHans => '双人对战',
    AppLanguage.zhHant => '雙人對戰',
    AppLanguage.ja => '2人対局',
    AppLanguage.ko => '2인 대국',
  };

  String get chooseColorLabel => switch (lang) {
    AppLanguage.vi => '2. Bạn cầm quân màu gì?',
    AppLanguage.en => '2. Choose your side:',
    AppLanguage.zhHans => '2. 选择执棋颜色：',
    AppLanguage.zhHant => '2. 選擇執棋顏色：',
    AppLanguage.ja => '2. 手番の選択：',
    AppLanguage.ko => '2. 진영 선택:',
  };

  String get firstTurnLabel => switch (lang) {
    AppLanguage.vi => '3. Thỏa thuận ai đi trước?',
    AppLanguage.en => '3. Who moves first?',
    AppLanguage.zhHans => '3. 谁先走棋：',
    AppLanguage.zhHant => '3. 誰先走棋：',
    AppLanguage.ja => '3. 先手の選択：',
    AppLanguage.ko => '3. 선공 선택:',
  };

  String get playerFirst => switch (lang) {
    AppLanguage.vi => 'Bạn đi trước',
    AppLanguage.en => 'You First',
    AppLanguage.zhHans => '玩家先走',
    AppLanguage.zhHant => '玩家先走',
    AppLanguage.ja => 'プレイヤー先手',
    AppLanguage.ko => '플레이어 선공',
  };

  String get aiFirst => switch (lang) {
    AppLanguage.vi => 'Máy đi trước',
    AppLanguage.en => 'AI First',
    AppLanguage.zhHans => '电脑先走',
    AppLanguage.zhHant => '電腦先走',
    AppLanguage.ja => 'AI先手',
    AppLanguage.ko => 'AI 선공',
  };

  String get timeLimitLabel => switch (lang) {
    AppLanguage.vi => 'Thời gian mỗi bên:',
    AppLanguage.en => 'Time Control:',
    AppLanguage.zhHans => '局时设置：',
    AppLanguage.zhHant => '局時設置：',
    AppLanguage.ja => '持ち時間：',
    AppLanguage.ko => '제한 시간:',
  };

  String get unlimitedTime => switch (lang) {
    AppLanguage.vi => 'Không giới hạn',
    AppLanguage.en => 'Unlimited',
    AppLanguage.zhHans => '不限时',
    AppLanguage.zhHant => '不限時',
    AppLanguage.ja => '無制限',
    AppLanguage.ko => '무제한',
  };

  String get cancel => switch (lang) {
    AppLanguage.vi => 'Hủy',
    AppLanguage.en => 'Cancel',
    AppLanguage.zhHans => '取消',
    AppLanguage.zhHant => '取消',
    AppLanguage.ja => 'キャンセル',
    AppLanguage.ko => '취소',
  };

  String get start => switch (lang) {
    AppLanguage.vi => 'Bắt đầu',
    AppLanguage.en => 'Start',
    AppLanguage.zhHans => '开始',
    AppLanguage.zhHant => '開始',
    AppLanguage.ja => '対局開始',
    AppLanguage.ko => '시작',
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

      (AppLanguage.ja, 1) => 'Lv.1：入門',
      (AppLanguage.ja, 5) => 'Lv.2：初級者',
      (AppLanguage.ja, 10) => 'Lv.3：中級者',
      (AppLanguage.ja, 15) => 'Lv.4：大師',
      (AppLanguage.ja, _) => 'Lv.5：特級大師',

      (AppLanguage.ko, 1) => 'Lv.1: 입문',
      (AppLanguage.ko, 5) => 'Lv.2: 초급자',
      (AppLanguage.ko, 10) => 'Lv.3: 중급자',
      (AppLanguage.ko, 15) => 'Lv.4: 대사',
      (AppLanguage.ko, _) => 'Lv.5: 특급대사',
    };

    return '$label  $stars';
  }

  String difficultyNameOnly(int skillLevel) {
    return switch ((lang, skillLevel)) {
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

      (AppLanguage.ja, 1) => 'Lv.1：入門',
      (AppLanguage.ja, 5) => 'Lv.2：初級者',
      (AppLanguage.ja, 10) => 'Lv.3：中級者',
      (AppLanguage.ja, 15) => 'Lv.4：大師',
      (AppLanguage.ja, _) => 'Lv.5：特級大師',

      (AppLanguage.ko, 1) => 'Lv.1: 입문',
      (AppLanguage.ko, 5) => 'Lv.2: 초급자',
      (AppLanguage.ko, 10) => 'Lv.3: 중급자',
      (AppLanguage.ko, 15) => 'Lv.4: 대사',
      (AppLanguage.ko, _) => 'Lv.5: 특급대사',
    };
  }

  String difficultyStars(int skillLevel) {
    return switch (skillLevel) {
      1 => '★☆☆☆☆',
      5 => '★★☆☆☆',
      10 => '★★★☆☆',
      15 => '★★★★☆',
      _ => '★★★★★',
    };
  }

  String get endgamePuzzles => switch (lang) {
    AppLanguage.vi => 'Kho Cờ Thế',
    AppLanguage.en => 'Endgame Puzzles',
    AppLanguage.zhHans => '残局闯关',
    AppLanguage.zhHant => '殘局闖關',
    AppLanguage.ja => '詰将棋 (残局)',
    AppLanguage.ko => '묘수풀이 (잔국)',
  };

  String get puzzleEasy => switch (lang) {
    AppLanguage.vi => 'Cơ bản',
    AppLanguage.en => 'Basic',
    AppLanguage.zhHans => '入门',
    AppLanguage.zhHant => '入門',
    AppLanguage.ja => '初級',
    AppLanguage.ko => '초급',
  };

  String get puzzleMedium => switch (lang) {
    AppLanguage.vi => 'Trung cấp',
    AppLanguage.en => 'Intermediate',
    AppLanguage.zhHans => '进阶',
    AppLanguage.zhHant => '進階',
    AppLanguage.ja => '中級',
    AppLanguage.ko => '중급',
  };

  String get puzzleHard => switch (lang) {
    AppLanguage.vi => 'Cao cấp',
    AppLanguage.en => 'Master',
    AppLanguage.zhHans => '江湖名局',
    AppLanguage.zhHant => '江湖名局',
    AppLanguage.ja => '上級',
    AppLanguage.ko => '고급',
  };

  String get puzzleSolved => switch (lang) {
    AppLanguage.vi => 'GIẢI THẾ THÀNH CÔNG!',
    AppLanguage.en => 'PUZZLE SOLVED!',
    AppLanguage.zhHans => '破局成功！',
    AppLanguage.zhHant => '破局成功！',
    AppLanguage.ja => '詰み達成！',
    AppLanguage.ko => '묘수풀이 성공!',
  };

  String get nextPuzzle => switch (lang) {
    AppLanguage.vi => 'Thế tiếp theo',
    AppLanguage.en => 'Next Puzzle',
    AppLanguage.zhHans => '下一关',
    AppLanguage.zhHant => '下一關',
    AppLanguage.ja => '次の問題',
    AppLanguage.ko => '다음 문제',
  };

  String get customBoardEditor => switch (lang) {
    AppLanguage.vi => 'Xếp bàn cờ',
    AppLanguage.en => 'Board Editor',
    AppLanguage.zhHans => '自定义摆棋',
    AppLanguage.zhHant => '自定義擺棋',
    AppLanguage.ja => '盤面編集',
    AppLanguage.ko => '기물 배치',
  };

  String get myCustomPuzzles => switch (lang) {
    AppLanguage.vi => 'Thế cờ của tôi',
    AppLanguage.en => 'My Puzzles',
    AppLanguage.zhHans => '我的残局',
    AppLanguage.zhHant => '我的殘局',
    AppLanguage.ja => '自作問題',
    AppLanguage.ko => '나만의 묘수',
  };

  String get clearBoard => switch (lang) {
    AppLanguage.vi => 'Xóa trống',
    AppLanguage.en => 'Clear',
    AppLanguage.zhHans => '清空',
    AppLanguage.zhHant => '清空',
    AppLanguage.ja => 'クリア',
    AppLanguage.ko => '비우기',
  };

  String get resetBoard => switch (lang) {
    AppLanguage.vi => 'Xếp đủ quân',
    AppLanguage.en => 'Full Board',
    AppLanguage.zhHans => '初始阵型',
    AppLanguage.zhHant => '初始陣型',
    AppLanguage.ja => '初期配置',
    AppLanguage.ko => '초기 배치',
  };

  String get savePuzzle => switch (lang) {
    AppLanguage.vi => 'Lưu thế cờ',
    AppLanguage.en => 'Save Puzzle',
    AppLanguage.zhHans => '保存残局',
    AppLanguage.zhHant => '保存殘局',
    AppLanguage.ja => '問題を保存',
    AppLanguage.ko => '저장하기',
  };

  String get playNow => switch (lang) {
    AppLanguage.vi => 'Giải ngay',
    AppLanguage.en => 'Play Now',
    AppLanguage.zhHans => '立即挑战',
    AppLanguage.zhHant => '立即挑戰',
    AppLanguage.ja => '今すぐ挑戦',
    AppLanguage.ko => '바로 풀기',
  };

  String get puzzleNameHint => switch (lang) {
    AppLanguage.vi => 'Nhập tên thế cờ...',
    AppLanguage.en => 'Enter puzzle name...',
    AppLanguage.zhHans => '输入残局名称...',
    AppLanguage.zhHant => '輸入殘局名稱...',
    AppLanguage.ja => '問題名を入力...',
    AppLanguage.ko => '문제 이름 입력...',
  };

  String get missingGeneralsError => switch (lang) {
    AppLanguage.vi => 'Bàn cờ phải có đủ cả Tướng Đỏ và Tướng Đen!',
    AppLanguage.en => 'Both Red and Black Generals are required!',
    AppLanguage.zhHans => '棋盘上必须同时有红帅和黑将！',
    AppLanguage.zhHant => '棋盤上必須同時有紅帥和黑將！',
    AppLanguage.ja => '紅帥と黒将の両方が盤上に必要です！',
    AppLanguage.ko => '홍수와 흑장이 모두 있어야 합니다!',
  };

  String get noCustomPuzzlesYet => switch (lang) {
    AppLanguage.vi => 'Chưa có thế cờ tự tạo nào. Hãy bấm "Xếp bàn cờ" để tạo!',
    AppLanguage.en =>
      'No custom puzzles yet. Tap "Board Editor" to create one!',
    AppLanguage.zhHans => '暂无自定义残局，点击“自定义摆棋”创建！',
    AppLanguage.zhHant => '暫無自定義殘局，點擊「自定義擺棋」創建！',
    AppLanguage.ja => '自作問題はまだありません。「盤面編集」から作成できます！',
    AppLanguage.ko => '아직 만든 문제가 없습니다. "기물 배치"를 눌러 만들어 보세요!',
  };

  String get checkAlert => switch (lang) {
    AppLanguage.vi => 'CHIẾU TƯỚNG!',
    AppLanguage.en => 'CHECK!',
    AppLanguage.zhHans => '将军！',
    AppLanguage.zhHant => '將軍！',
    AppLanguage.ja => '王手！',
    AppLanguage.ko => '장군!',
  };

  String puzzleMovesProgress(int maxMoves, int left) => switch (lang) {
    AppLanguage.vi => 'Giải thế sau $maxMoves nước • Còn lại: $left',
    AppLanguage.en => 'Mate in $maxMoves moves • Left: $left',
    AppLanguage.zhHans => '$maxMoves 步内绝杀 • 剩余: $left',
    AppLanguage.zhHant => '$maxMoves 步內絕殺 • 剩餘: $left',
    AppLanguage.ja => '$maxMoves 手以内で詰み • 残り: $left',
    AppLanguage.ko => '$maxMoves수 이내 외통수 • 남은 수: $left',
  };

  String get outOfMovesDefeat => switch (lang) {
    AppLanguage.vi => 'HẾT SỐ NƯỚC QUY ĐỊNH (THẤT BẠI)!',
    AppLanguage.en => 'OUT OF MOVES (DEFEAT)!',
    AppLanguage.zhHans => '步数用尽（挑战失败）！',
    AppLanguage.zhHant => '步數用盡（挑戰失敗）！',
    AppLanguage.ja => '規定手数オーバー（失敗）！',
    AppLanguage.ko => '제한 수 초과 (패배)!',
  };
}
