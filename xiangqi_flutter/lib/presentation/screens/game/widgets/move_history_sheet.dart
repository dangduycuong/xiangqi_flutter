import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:xiangqi_flutter/core/utils/xiangqi_notation_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';

class MoveHistorySheet extends StatelessWidget {
  final List<MoveNotationEntry> history;
  final String currentFen;
  final Map<String, String> texts;

  const MoveHistorySheet({
    super.key,
    required this.history,
    required this.currentFen,
    required this.texts,
  });

  static void show(
    BuildContext context, {
    required List<MoveNotationEntry> history,
    required String currentFen,
    required Map<String, String> texts,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF26150A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => MoveHistorySheet(
        history: history,
        currentFen: currentFen,
        texts: texts,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book, color: Color(0xFFE6C280)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    texts['sheetTitle']!,
                    style: const TextStyle(
                      color: Color(0xFFF5E6C8),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: currentFen));
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(texts['copiedMsg']!)),
                    );
                  },
                  icon: const Icon(
                    Icons.copy,
                    size: 16,
                    color: Color(0xFFE6C280),
                  ),
                  label: Text(
                    texts['copyFen']!,
                    style: const TextStyle(color: Color(0xFFE6C280)),
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white24),
            SizedBox(
              height: 240,
              child: history.isEmpty
                  ? Center(
                      child: Text(
                        texts['emptyList']!,
                        style: const TextStyle(color: Colors.white60),
                      ),
                    )
                  : ListView.separated(
                      itemCount: history.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: Colors.white12),
                      itemBuilder: (_, index) {
                        final item = history[index];
                        final isRed = item.side == Side.red;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 36,
                                child: Text(
                                  '#${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isRed
                                      ? const Color(0xFFC62828)
                                      : const Color(0xFF37474F),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isRed ? texts['red']! : texts['black']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                item.notation,
                                style: const TextStyle(
                                  color: Color(0xFFF5E6C8),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
