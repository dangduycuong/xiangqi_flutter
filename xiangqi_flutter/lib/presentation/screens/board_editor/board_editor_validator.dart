import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';

class BoardEditorValidator {
  static String getErrorText(
    BoardValidationError error,
    AppLanguage language,
    AppStrings s,
  ) {
    if (error == BoardValidationError.missingGenerals) {
      return s.missingGeneralsError;
    }
    return switch ((language, error)) {
      (AppLanguage.vi, BoardValidationError.invalidPieceCount) =>
        'Số lượng quân cờ vượt quá quy định!',
      (AppLanguage.vi, BoardValidationError.invalidPiecePosition) =>
        'Vị trí Tướng, Sĩ, Tượng hoặc Tốt sai luật cờ tướng!',
      (AppLanguage.vi, BoardValidationError.facingGenerals) =>
        'Hai Tướng không được đối mặt trực tiếp!',
      (AppLanguage.vi, BoardValidationError.opponentInCheck) =>
        'Thế cờ không hợp lệ: Đối phương đang bị chiếu tướng!',
      (AppLanguage.vi, _) => 'Bên đi trước đã hết nước đi hợp lệ!',

      (AppLanguage.en, BoardValidationError.invalidPieceCount) =>
        'Too many pieces of the same type!',
      (AppLanguage.en, BoardValidationError.invalidPiecePosition) =>
        'Invalid position for General, Advisor, Elephant, or Soldier!',
      (AppLanguage.en, BoardValidationError.facingGenerals) =>
        'Generals cannot face each other directly!',
      (AppLanguage.en, BoardValidationError.opponentInCheck) =>
        'Invalid board: Opponent General is already in check!',
      (AppLanguage.en, _) => 'The side to move has no legal moves left!',

      (AppLanguage.zhHans, BoardValidationError.invalidPieceCount) =>
        '棋子数量超过规则限制！',
      (AppLanguage.zhHans, BoardValidationError.invalidPiecePosition) =>
        '帅/将、仕/士、相/象或兵/卒位置不合法！',
      (AppLanguage.zhHans, BoardValidationError.facingGenerals) => '将帅不能直接对面！',
      (AppLanguage.zhHans, BoardValidationError.opponentInCheck) =>
        '非法局面：非行棋方正被将军！',
      (AppLanguage.zhHans, _) => '先走方已无合法着法！',

      (AppLanguage.zhHant, BoardValidationError.invalidPieceCount) =>
        '棋子數量超過規則限制！',
      (AppLanguage.zhHant, BoardValidationError.invalidPiecePosition) =>
        '帥/將、仕/士、相/象或兵/卒位置不合法！',
      (AppLanguage.zhHant, BoardValidationError.facingGenerals) => '將帥不能直接對面！',
      (AppLanguage.zhHant, BoardValidationError.opponentInCheck) =>
        '非法局面：非行棋方正被將軍！',
      (AppLanguage.zhHant, _) => '先走方已無合法著法！',

      (AppLanguage.ja, BoardValidationError.invalidPieceCount) =>
        '駒の数が規定を超えています！',
      (AppLanguage.ja, BoardValidationError.invalidPiecePosition) =>
        '将・士・象・兵の配置がルール違反です！',
      (AppLanguage.ja, BoardValidationError.facingGenerals) =>
        '将と帥が直接向き合うことはできません！',
      (AppLanguage.ja, BoardValidationError.opponentInCheck) =>
        '不正な盤面：相手がすでに王手されています！',
      (AppLanguage.ja, _) => '手番側に合法手がありません！',

      (AppLanguage.ko, BoardValidationError.invalidPieceCount) =>
        '기물 수가 규칙을 초과했습니다!',
      (AppLanguage.ko, BoardValidationError.invalidPiecePosition) =>
        '장/수, 사, 상, 졸/병의 위치가 규칙에 어긋납니다!',
      (AppLanguage.ko, BoardValidationError.facingGenerals) =>
        '장과 수가 직접 마주볼 수 없습니다!',
      (AppLanguage.ko, BoardValidationError.opponentInCheck) =>
        '잘못된 배치: 상대 왕이 이미 장군 상태입니다!',
      (AppLanguage.ko, _) => '선공 측에 둘 수 있는 합법적인 수가 없습니다!',
    };
  }
}
