class StringsKo {
  static const String appTitle = '샹치 (중국장기)';
  static const String redSide = '홍 (초)';
  static const String blackSide = '흑 (한)';

  static String rankName(int skillLevel) => switch (skillLevel) {
    1 => '입문',
    5 => '초급자',
    10 => '중급자',
    15 => '대사',
    _ => '특급대사',
  };

  static String aiThinking(int skillLevel) =>
      '${rankName(skillLevel)} 수읽기 중...';

  static const String youWon = '승리 (외통수)!';
  static const String aiWon = '패배 (외통수)!';
  static String yourTurn(String side) => '당신의 차례 ($side)';
  static String aiTurn(String side) => 'AI 차례 ($side)';
  static String forcingAiMove(String side) => 'AI 수 지정 ($side)';

  static const String undo = '무르기';
  static const String forceMove = '수 지정';
  static const String cancelForce = '지정 취소';
  static const String hint = '힌트';
  static const String newGame = '새 대국';
  static const String newGameSetup = '새 대국 설정';
  static const String gameModeLabel = '1. 대국 모드:';
  static const String vsAiMode = 'AI 대국';
  static const String twoPlayersMode = '2인 대국';
  static const String chooseColorLabel = '2. 진영 선택:';
  static const String firstTurnLabel = '3. 선공 선택:';
  static const String playerFirst = '플레이어 선공';
  static const String aiFirst = 'AI 선공';
  static const String timeLimitLabel = '제한 시간:';
  static const String unlimitedTime = '무제한';
  static const String cancel = '취소';
  static const String start = '시작';

  static String difficultyNameOnly(int skillLevel) => switch (skillLevel) {
    1 => 'Lv.1: 입문',
    5 => 'Lv.2: 초급자',
    10 => 'Lv.3: 중급자',
    15 => 'Lv.4: 대사',
    _ => 'Lv.5: 특급대사',
  };

  static const String endgamePuzzles = '묘수풀이 (잔국)';
  static const String puzzleEasy = '초급';
  static const String puzzleMedium = '중급';
  static const String puzzleHard = '고급';
  static const String puzzleSolved = '묘수풀이 성공!';
  static const String nextPuzzle = '다음 문제';
  static const String customBoardEditor = '기물 배치';
  static const String myCustomPuzzles = '나만의 묘수';
  static const String clearBoard = '비우기';
  static const String resetBoard = '초기 배치';
  static const String savePuzzle = '저장하기';
  static const String playNow = '바로 풀기';
  static const String puzzleNameHint = '문제 이름 입력...';
  static const String missingGeneralsError = '홍수와 흑장이 모두 있어야 합니다!';
  static const String noCustomPuzzlesYet =
      '아직 만든 문제가 없습니다. "기물 배치"를 눌러 만들어 보세요!';
  static const String checkAlert = '장군!';
  static String puzzleMovesProgress(int maxMoves, int left) =>
      '$maxMoves수 이내 외통수 • 남은 수: $left';
  static const String outOfMovesDefeat = '제한 수 초과 (패배)!';
}
