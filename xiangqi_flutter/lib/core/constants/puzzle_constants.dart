import 'package:xiangqi_flutter/core/localization/app_strings.dart';

enum PuzzleDifficulty { easy, medium, hard }

class XiangqiPuzzle {
  final String id;
  final PuzzleDifficulty difficulty;
  final String fen;
  final Map<AppLanguage, String> titles;
  final Map<AppLanguage, String> hints;
  final bool isCustom;
  final int? maxMoves;

  const XiangqiPuzzle({
    required this.id,
    required this.difficulty,
    required this.fen,
    required this.titles,
    required this.hints,
    this.isCustom = false,
    this.maxMoves,
  });

  String title(AppLanguage lang) => titles[lang] ?? titles[AppLanguage.vi]!;
  String hint(AppLanguage lang) => hints[lang] ?? hints[AppLanguage.vi]!;
}

typedef PuzzleList = List<XiangqiPuzzle>;

class PuzzleConstants {
  static const PuzzleList puzzles = [
    // ==================== CẤP ĐỘ 1: CƠ BẢN (SÁT PHÁP 1-3 NƯỚC) ====================
    XiangqiPuzzle(
      id: 'p_easy_1',
      difficulty: PuzzleDifficulty.easy,
      fen: '3k5/4a4/9/4N4/9/9/9/4C4/9/4K4 w - - 0 1',
      maxMoves: 3,
      titles: {
        AppLanguage.vi: '1. Mã Hậu Pháo (Sát 3 nước)',
        AppLanguage.en: '1. Horse-Behind-Cannon (Mate in 3)',
        AppLanguage.zhHans: '1. 马后炮（三步杀）',
        AppLanguage.zhHant: '1. 馬後砲（三步殺）',
        AppLanguage.ja: '1. 馬後砲（3手詰め）',
        AppLanguage.ko: '1. 마후포 (3수 외통수)',
      },
      hints: {
        AppLanguage.vi:
            'Nhảy Mã chiếu tướng sao cho tạo ngòi cho Pháo trung lộ.',
        AppLanguage.en: 'Check with the Horse so it acts as a screen for the central Cannon.',
        AppLanguage.zhHans: '跳马将军，同时为中炮架起炮台。',
        AppLanguage.zhHant: '跳馬將軍，同時為中砲架起砲台。',
        AppLanguage.ja: '馬を跳ねて王手をかけ、中砲の砲台を作ります。',
        AppLanguage.ko: '마로 장군을 부르면서 중앙 포의 포다리를 만드세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_easy_2',
      difficulty: PuzzleDifficulty.easy,
      fen: '4k4/9/9/9/9/9/9/9/3R5/3K1R3 w - - 0 1',
      maxMoves: 2,
      titles: {
        AppLanguage.vi: '2. Song Xe Thác (Sát 2 nước)',
        AppLanguage.en: '2. Twin Chariots (Mate in 2)',
        AppLanguage.zhHans: '2. 双车错（两步杀）',
        AppLanguage.zhHant: '2. 雙車錯（兩步殺）',
        AppLanguage.ja: '2. 双車錯（2手詰め）',
        AppLanguage.ko: '2. 쌍차착 (2수 외통수)',
      },
      hints: {
        AppLanguage.vi:
            'Dùng hai Xe luân phiên chiếu ngang và chiếu dọc ép Tướng vào góc.',
        AppLanguage.en:
            'Alternate horizontal and vertical checks with both Chariots.',
        AppLanguage.zhHans: '双车交替横竖将军，封死黑将退路。',
        AppLanguage.zhHant: '雙車交替橫豎將軍，封死黑將退路。',
        AppLanguage.ja: '2枚の車で縦横に交互に王手をかけ、逃げ道を塞ぎます。',
        AppLanguage.ko: '두 차로 가로와 세로로 번갈아 장군을 불러 퇴로를 막으세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_easy_3',
      difficulty: PuzzleDifficulty.easy,
      fen: '3k5/9/9/3N5/9/9/9/9/9/3KR4 w - - 0 1',
      maxMoves: 2,
      titles: {
        AppLanguage.vi: '3. Ngọa Tào Mã (Sát 2 nước)',
        AppLanguage.en: '3. Crouching Slot Horse (Mate in 2)',
        AppLanguage.zhHans: '3. 卧槽马（两步杀）',
        AppLanguage.zhHant: '3. 臥槽馬（兩步殺）',
        AppLanguage.ja: '3. 臥槽馬（2手詰め）',
        AppLanguage.ko: '3. 와조마 (2수 외통수)',
      },
      hints: {
        AppLanguage.vi:
            'Nhảy Mã vào vị trí ngọa tào góc cung rồi đâm Xe xuống đáy.',
        AppLanguage.en: 'Jump the Horse to the corner of the palace, then slam the Chariot to the bottom.',
        AppLanguage.zhHans: '跳马挂角将军，随后沉底车绝杀。',
        AppLanguage.zhHant: '跳馬掛角將軍，隨後沉底車絕殺。',
        AppLanguage.ja: '九宮の角に馬を跳ねて王手し、車を最下段へ打ち込みます。',
        AppLanguage.ko: '궁 귀퉁이로 마를 띄워 장군한 뒤 차를 바닥으로 내리꽂으세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_easy_4',
      difficulty: PuzzleDifficulty.easy,
      fen: '3k5/4P4/9/9/9/9/9/9/9/4K4 w - - 0 1',
      maxMoves: 1,
      titles: {
        AppLanguage.vi: '4. Bạch Diện Thư Sinh (Sát 1 nước)',
        AppLanguage.en: '4. White-Faced Scholar (Mate in 1)',
        AppLanguage.zhHans: '4. 白脸将（一步杀）',
        AppLanguage.zhHant: '4. 白臉將（一步殺）',
        AppLanguage.ja: '4. 白顔将（1手詰め）',
        AppLanguage.ko: '4. 백면장 (1수 외통수)',
      },
      hints: {
        AppLanguage.vi:
            'Mặt Tướng Đỏ đã khóa lộ giữa, đẩy Tốt áp sát chiếu bí.',
        AppLanguage.en: 'The Red General controls the center file; push the Pawn to checkmate.',
        AppLanguage.zhHans: '红帅已锁住中路，平兵或进兵即可绝杀。',
        AppLanguage.zhHant: '紅帥已鎖住中路，平兵或進兵即可絕殺。',
        AppLanguage.ja: '紅帥が中央の筋を封じているため、兵を寄せて詰みとなります。',
        AppLanguage.ko: '홍수가 중앙 줄을 막고 있으니 졸/병을 붙여 외통수를 만드세요.',
      },
    ),
    // ==================== CẤP ĐỘ 2: TRUNG CẤP (SÁT PHÁP 5-6 NƯỚC) ====================
    XiangqiPuzzle(
      id: 'p_med_1',
      difficulty: PuzzleDifficulty.medium,
      fen: '3k1ab2/4a4/4b4/9/9/9/9/4C4/4R4/4K4 w - - 0 1',
      maxMoves: 6,
      titles: {
        AppLanguage.vi: '5. Pháo Trống Phá Sĩ Tượng',
        AppLanguage.en: '5. Hollow Cannon Breakthrough',
        AppLanguage.zhHans: '5. 空头炮破士象',
        AppLanguage.zhHant: '5. 空頭砲破士象',
        AppLanguage.ja: '5. 空頭砲の突破',
        AppLanguage.ko: '5. 공두포 파사상',
      },
      hints: {
        AppLanguage.vi:
            'Thí Xe chém Sĩ tâm để mở đường cho Pháo trống khống chế trung lộ.',
        AppLanguage.en: 'Sacrifice the Chariot for the central Advisor to unleash the Hollow Cannon.',
        AppLanguage.zhHans: '弃车砍中士，架起空头炮锁定中路。',
        AppLanguage.zhHant: '棄車砍中士，架起空頭砲鎖定中路。',
        AppLanguage.ja: '車を犠牲にして中央の士を取り、空頭砲で中央を制圧します。',
        AppLanguage.ko: '차를 희생해 중앙 사를 잡고 공두포로 중앙을 장악하세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_med_2',
      difficulty: PuzzleDifficulty.medium,
      fen: '4k4/4a4/3ab4/9/2N6/9/9/9/9/3K1R3 w - - 0 1',
      maxMoves: 6,
      titles: {
        AppLanguage.vi: '6. Điếu Ngư Mã (Mã Câu Cá)',
        AppLanguage.en: '6. Fishing Horse Trap',
        AppLanguage.zhHans: '6. 钓鱼马杀法',
        AppLanguage.zhHant: '6. 釣魚馬殺法',
        AppLanguage.ja: '6. 釣魚馬殺法',
        AppLanguage.ko: '6. 조어마 살법',
      },
      hints: {
        AppLanguage.vi: 'Đưa Mã vào vị trí điếu ngư (cách Tướng 2 ô ngang 1 ô dọc) khóa chân Tướng.',
        AppLanguage.en: 'Place the Horse on the fishing square to freeze the Black General.',
        AppLanguage.zhHans: '马跃钓鱼位封锁黑将，配合底车取胜。',
        AppLanguage.zhHant: '馬躍釣魚位封鎖黑將，配合底車取勝。',
        AppLanguage.ja: '馬を釣魚の位置に配置して黒将の動きを封じ、車で仕留めます。',
        AppLanguage.ko: '마를 조어 위치에 놓아 흑장의 움직임을 묶고 차로 마무리하세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_med_3',
      difficulty: PuzzleDifficulty.medium,
      fen: '3ak4/9/4b4/4P4/9/9/9/3C5/4C4/4K4 w - - 0 1',
      maxMoves: 6,
      titles: {
        AppLanguage.vi: '7. Thiên Địa Pháo',
        AppLanguage.en: '7. Heaven and Earth Cannons',
        AppLanguage.zhHans: '7. 天地炮绝杀',
        AppLanguage.zhHant: '7. 天地砲絕殺',
        AppLanguage.ja: '7. 天地砲絶殺',
        AppLanguage.ko: '7. 천지포 절살',
      },
      hints: {
        AppLanguage.vi: 'Một Pháo cắm đáy làm ngòi, một Pháo đóng đầu khóa chặt cung Tướng.',
        AppLanguage.en: 'One Cannon dives to the bottom rank while the other controls the center file.',
        AppLanguage.zhHans: '一炮沉底，一炮镇中，形成天地炮杀局。',
        AppLanguage.zhHant: '一砲沉底，一砲鎮中，形成天地砲殺局。',
        AppLanguage.ja: '1枚の砲を最下段に沈め、もう1枚で中央を制する天地砲の形を作ります。',
        AppLanguage.ko: '한 포는 바닥에 내리고 다른 포는 중앙을 제압해 천지포를 만드세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_med_4',
      difficulty: PuzzleDifficulty.medium,
      fen: '4k4/4a4/9/3P1P3/9/9/9/9/9/4K4 w - - 0 1',
      maxMoves: 6,
      titles: {
        AppLanguage.vi: '8. Nhị Quỷ Phách Môn (Hai Tốt Đánh Cửa)',
        AppLanguage.en: '8. Twin Pawns Knocking at the Gate',
        AppLanguage.zhHans: '8. 二鬼拍门',
        AppLanguage.zhHant: '8. 二鬼拍門',
        AppLanguage.ja: '8. 二鬼拍門',
        AppLanguage.ko: '8. 이귀박문',
      },
      hints: {
        AppLanguage.vi: 'Đưa hai Tốt áp sát hai bên sườn Sĩ tâm để khóa chặt đường thoát của Tướng.',
        AppLanguage.en:
            'Advance both Pawns to the palace flanks to suffocate the General.',
        AppLanguage.zhHans: '双兵左右夹击九宫肋道，困死黑将。',
        AppLanguage.zhHant: '雙兵左右夾擊九宮肋道，困死黑將。',
        AppLanguage.ja: '2枚の兵を九宮の両脇に迫らせ、黒将を窒息させます。',
        AppLanguage.ko: '두 병을 궁 양옆으로 바짝 붙여 흑장의 퇴로를 완전히 막으세요.',
      },
    ),

    // ==================== CẤP ĐỘ 3: CAO CẤP (CỜ THẾ GIANG HỒ) ====================
    XiangqiPuzzle(
      id: 'p_hard_1',
      difficulty: PuzzleDifficulty.hard,
      fen: '2bak4/4a4/4b4/9/9/9/9/4R4/4C4/3K5 w - - 0 1',
      maxMoves: 10,
      titles: {
        AppLanguage.vi: '9. Đơn Xe Pháo Phá Sĩ Tượng Toàn',
        AppLanguage.en: '9. Chariot & Cannon vs Full Defense',
        AppLanguage.zhHans: '9. 车炮破士象全',
        AppLanguage.zhHant: '9. 車砲破士象全',
        AppLanguage.ja: '9. 車砲で士象全を破る',
        AppLanguage.ko: '9. 차포 파사상전',
      },
      hints: {
        AppLanguage.vi: 'Dùng Pháo lồng hoặc Pháo giác kết hợp Xe dồn ép hàng phòng ngự Sĩ Tượng.',
        AppLanguage.en: 'Coordinate the Chariot and Cannon to overload the Advisors and Elephants.',
        AppLanguage.zhHans: '车炮协同牵制士象，寻找破绽一击制胜。',
        AppLanguage.zhHant: '車砲協同牽制士象，尋找破綻一擊制胜。',
        AppLanguage.ja: '車と砲を連携させて士象の守備を揺さぶり、隙を突きます。',
        AppLanguage.ko: '차와 포의 협공으로 사상 수비를 흔들어 빈틈을 노리세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_hard_2',
      difficulty: PuzzleDifficulty.hard,
      fen: '3ak4/9/4b4/9/2b6/9/9/4N4/4R4/4K4 w - - 0 1',
      maxMoves: 8,
      titles: {
        AppLanguage.vi: '10. Xe Mã Lãnh Huyết',
        AppLanguage.en: '10. Cold-Blooded Chariot & Horse',
        AppLanguage.zhHans: '10. 车马冷着绝杀',
        AppLanguage.zhHant: '10. 車馬冷著絕殺',
        AppLanguage.ja: '10. 車馬の冷着詰み',
        AppLanguage.ko: '10. 차마 냉착 절살',
      },
      hints: {
        AppLanguage.vi: 'Không vội chiếu tướng ngay, hãy nhảy Mã khóa đường thoát trước khi tung đòn quyết định.',
        AppLanguage.en: 'Don’t check immediately; jump the Horse to cut off escape squares first.',
        AppLanguage.zhHans: '先跳马封锁将门，走出一招无声冷着。',
        AppLanguage.zhHant: '先跳馬封鎖將門，走出一招無聲冷著。',
        AppLanguage.ja: 'すぐに王手せず、まず馬を跳ねて逃げ道を塞ぐ静かな一手を指します。',
        AppLanguage.ko: '바로 장군하지 말고 먼저 마를 띄워 퇴로를 차단하는 묘수를 두세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_hard_3',
      difficulty: PuzzleDifficulty.hard,
      fen: '3akab2/9/4b4/9/9/9/9/3C1N3/4R4/4K4 w - - 0 1',
      maxMoves: 10,
      titles: {
        AppLanguage.vi: '11. Tam Tử Quy Biên',
        AppLanguage.en: '11. Three Pieces Returning to the Flank',
        AppLanguage.zhHans: '11. 三子归边',
        AppLanguage.zhHant: '11. 三子歸邊',
        AppLanguage.ja: '11. 三子帰辺',
        AppLanguage.ko: '11. 삼자귀변',
      },
      hints: {
        AppLanguage.vi: 'Tập trung cả Xe, Pháo, Mã đánh dồn vào một cánh cung Tướng đối phương.',
        AppLanguage.en: 'Concentrate Chariot, Cannon, and Horse onto a single flank of the palace.',
        AppLanguage.zhHans: '车马炮三子集结一侧，强行攻破九宫。',
        AppLanguage.zhHant: '車馬砲三子集結一側，强行攻破九宫。',
        AppLanguage.ja: '車・馬・砲の3枚を片翼に集中させ、九宮を一気に突破します。',
        AppLanguage.ko: '차, 마, 포 세 기물을 한쪽 측면에 집중시켜 궁을 돌파하세요.',
      },
    ),
    XiangqiPuzzle(
      id: 'p_hard_4',
      difficulty: PuzzleDifficulty.hard,
      fen: '2baka3/9/4b4/4P4/9/9/9/4C4/3R1R3/4K4 w - - 0 1',
      maxMoves: 10,
      titles: {
        AppLanguage.vi: '12. Đại Đao Khoét Tim',
        AppLanguage.en: '12. Heart-Piercing Saber',
        AppLanguage.zhHans: '12. 大刀剜心',
        AppLanguage.zhHant: '12. 大刀剜心',
        AppLanguage.ja: '12. 大刀剜心',
        AppLanguage.ko: '12. 대도완심',
      },
      hints: {
        AppLanguage.vi: 'Dùng Xe chém thẳng vào Sĩ tâm có Pháo yểm trợ để phá tan trung cung.',
        AppLanguage.en: 'Slice the central Advisor with the Chariot backed by the central Cannon.',
        AppLanguage.zhHans: '重炮掩护下，弃车直砍中心士，大刀剜心！',
        AppLanguage.zhHant: '重砲掩護下，棄車直砍中心士，大刀剜心！',
        AppLanguage.ja: '砲の援護のもと、車で中央の士を大胆に斬り捨てる大刀剜心の妙手！',
        AppLanguage.ko: '포의 엄호를 받아 차로 중앙 사를 과감히 베어내는 대도완심의 묘수!',
      },
    ),
  ];
}
