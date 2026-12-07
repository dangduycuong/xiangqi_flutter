class StringsVi {
  static const String appTitle = 'Cờ Tướng';
  static const String redSide = 'Quân Đỏ';
  static const String blackSide = 'Quân Đen';

  static String rankName(int skillLevel) => switch (skillLevel) {
    1 => 'Nhập môn',
    5 => 'Kỳ sĩ',
    10 => 'Kỳ thủ',
    15 => 'Đại sư',
    _ => 'Kỳ vương',
  };

  static String aiThinking(int skillLevel) =>
      '${rankName(skillLevel)} đang tính...';

  static const String youWon = 'CHIẾN THẮNG (CHIẾU BÍ)!';
  static const String aiWon = 'THẤT BẠI (CHIẾU BÍ)!';
  static String yourTurn(String side) => 'Lượt của bạn ($side)';
  static String aiTurn(String side) => 'Lượt của Máy ($side)';
  static String forcingAiMove(String side) => 'ÉP NƯỚC MÁY ($side)';

  static const String undo = 'Đi lại';
  static const String forceMove = 'Ép nước';
  static const String cancelForce = 'Hủy ép';
  static const String hint = 'Gợi ý';
  static const String newGame = 'Ván mới';
  static const String newGameSetup = 'Thiết lập ván mới';
  static const String gameModeLabel = '1. Chế độ chơi:';
  static const String vsAiMode = 'Đấu với Máy';
  static const String twoPlayersMode = '2 Người chơi';
  static const String chooseColorLabel = '2. Bạn cầm quân màu gì?';
  static const String firstTurnLabel = '3. Thỏa thuận ai đi trước?';
  static const String playerFirst = 'Bạn đi trước';
  static const String aiFirst = 'Máy đi trước';
  static const String timeLimitLabel = 'Thời gian mỗi bên:';
  static const String unlimitedTime = 'Không giới hạn';
  static const String cancel = 'Hủy';
  static const String start = 'Bắt đầu';

  static String difficultyNameOnly(int skillLevel) => switch (skillLevel) {
    1 => 'Cấp 1: Nhập môn',
    5 => 'Cấp 2: Kỳ sĩ',
    10 => 'Cấp 3: Kỳ thủ',
    15 => 'Cấp 4: Đại sư',
    _ => 'Cấp 5: Kỳ vương',
  };

  static const String endgamePuzzles = 'Kho Cờ Thế';
  static const String puzzleEasy = 'Cơ bản';
  static const String puzzleMedium = 'Trung cấp';
  static const String puzzleHard = 'Cao cấp';
  static const String puzzleSolved = 'GIẢI THẾ THÀNH CÔNG!';
  static const String nextPuzzle = 'Thế tiếp theo';
  static const String customBoardEditor = 'Xếp bàn cờ';
  static const String myCustomPuzzles = 'Thế cờ của tôi';
  static const String clearBoard = 'Xóa trống';
  static const String resetBoard = 'Xếp đủ quân';
  static const String savePuzzle = 'Lưu thế cờ';
  static const String playNow = 'Giải ngay';
  static const String puzzleNameHint = 'Nhập tên thế cờ...';
  static const String missingGeneralsError =
      'Bàn cờ phải có đủ cả Tướng Đỏ và Tướng Đen!';
  static const String noCustomPuzzlesYet =
      'Chưa có thế cờ tự tạo nào. Hãy bấm "Xếp bàn cờ" để tạo!';
  static const String checkAlert = 'CHIẾU TƯỚNG!';
  static String puzzleMovesProgress(int maxMoves, int left) =>
      'Giải thế sau $maxMoves nước • Còn lại: $left';
  static const String outOfMovesDefeat = 'HẾT SỐ NƯỚC QUY ĐỊNH (THẤT BẠI)!';
}
