import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_language.dart';
import 'package:xiangqi_flutter/core/utils/xiangqi_notation_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/screens/game/widgets/move_history_sheet.dart';

class GameEvaluationHistoryBar extends StatelessWidget {
  final GameState state;
  final AppLanguage language;

  const GameEvaluationHistoryBar({
    super.key,
    required this.state,
    required this.language,
  });

  Map<String, String> get _texts {
    switch (language) {
      case AppLanguage.vi:
        return {
          'red': 'Đỏ',
          'black': 'Đen',
          'emptyBar': 'Kỳ phổ: Chưa có nước đi',
          'sheetTitle': 'Kỳ Phổ Ván Đấu',
          'copyFen': 'Chép FEN',
          'copiedMsg': 'Đã sao chép chuỗi FEN thế cờ hiện tại',
          'emptyList': 'Chưa có nước đi nào được thực hiện.',
        };
      case AppLanguage.zhHans:
        return {
          'red': '红方',
          'black': '黑方',
          'emptyBar': '棋谱：暂无走法',
          'sheetTitle': '对局棋谱',
          'copyFen': '复制 FEN',
          'copiedMsg': '已复制当前局面 FEN',
          'emptyList': '暂无任何走棋记录。',
        };
      case AppLanguage.zhHant:
        return {
          'red': '紅方',
          'black': '黑方',
          'emptyBar': '棋譜：暫無走法',
          'sheetTitle': '對局棋譜',
          'copyFen': '複製 FEN',
          'copiedMsg': '已複製當前局面 FEN',
          'emptyList': '暫無任何走棋記錄。',
        };
      case AppLanguage.ja:
        return {
          'red': '紅',
          'black': '黒',
          'emptyBar': '棋譜：指し手なし',
          'sheetTitle': '対局棋譜',
          'copyFen': 'FENをコピー',
          'copiedMsg': '現在の局面FENをコピーしました',
          'emptyList': 'まだ指し手がありません。',
        };
      case AppLanguage.ko:
        return {
          'red': '초(홍)',
          'black': '한(흑)',
          'emptyBar': '기보: 착수 기록 없음',
          'sheetTitle': '대국 기보',
          'copyFen': 'FEN 복사',
          'copiedMsg': '현재 국면 FEN이 복사되었습니다',
          'emptyList': '아직 진행된 착수가 없습니다.',
        };
      case AppLanguage.en:
        return {
          'red': 'Red',
          'black': 'Black',
          'emptyBar': 'Notation: No moves yet',
          'sheetTitle': 'Match Move History',
          'copyFen': 'Copy FEN',
          'copiedMsg': 'Current board FEN copied to clipboard',
          'emptyList': 'No moves have been played yet.',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _texts;
    final evalScore = XiangqiNotationHelper.evaluateBoard(
      state.board,
      state.currentTurn,
    );
    final history = XiangqiNotationHelper.buildHistory(
      state.fenHistory,
      language: language,
    );
    final lastEntry = history.isNotEmpty ? history.last : null;

    final redRatio = (0.5 + (evalScore / 24.0)).clamp(0.1, 0.9);
    final formattedScore = evalScore >= 0
        ? '+${evalScore.toStringAsFixed(1)}'
        : evalScore.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => MoveHistorySheet.show(
          context,
          history: history,
          currentFen: state.fenHistory.last,
          texts: t,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2B180C).withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFD4A359).withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 92,
                height: 14,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: Colors.white24),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Expanded(
                      flex: (redRatio * 100).round(),
                      child: Container(color: const Color(0xFFC62828)),
                    ),
                    Expanded(
                      flex: ((1 - redRatio) * 100).round(),
                      child: Container(color: const Color(0xFF1E242B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formattedScore,
                style: TextStyle(
                  color: evalScore >= 0
                      ? const Color(0xFFFF8A80)
                      : const Color(0xFF90CAF9),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.history_edu, size: 15, color: Color(0xFFE6C280)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  lastEntry != null
                      ? '${lastEntry.moveNumber}. ${lastEntry.side == Side.red ? t['red'] : t['black']}: ${lastEntry.notation}'
                      : t['emptyBar']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFF5E6C8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 18,
                color: Color(0xFFD4A359),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
