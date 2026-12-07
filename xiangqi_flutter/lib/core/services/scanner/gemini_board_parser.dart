import 'dart:convert';

class GeminiBoardParser {
  static const Set<String> _allowedPieces = {
    'K',
    'A',
    'B',
    'N',
    'R',
    'C',
    'P',
    'k',
    'a',
    'b',
    'n',
    'r',
    'c',
    'p',
  };

  static const String prompt = '''
Bạn là đại kiện tướng và chuyên gia thị giác máy tính về Cờ Tướng (Xiangqi, bàn 10 hàng x 9 cột).
Bức ảnh đã được cắt gọn đúng 4 cạnh bàn cờ. Hãy phân tích kỹ bức ảnh và trả về tọa độ chính xác của TỪNG quân cờ dưới dạng JSON.

Quy ước hệ tọa độ:
- Bàn cờ có 10 hàng ngang đánh số "r" từ 0 (hàng trên cùng, phía quân Đen) đến 9 (hàng dưới cùng, phía quân Đỏ). Sông nằm giữa hàng 4 và hàng 5.
- Bàn cờ có 9 cột dọc đánh số "c" từ 0 (cột ngoài cùng bên trái) đến 8 (cột ngoài cùng bên phải).
- Cung Tướng Đen nằm ở r: 0..2, c: 3..5. Cung Tướng Đỏ nằm ở r: 7..9, c: 3..5.

Quy ước ký hiệu quân cờ "p":
- Quân ĐỎ (chữ đỏ hoặc viền đỏ, thường ở nửa dưới) dùng chữ IN HOA:
  + "K": Tướng Đỏ (帥)
  + "A": Sĩ Đỏ (仕)
  + "B": Tượng Đỏ (相)
  + "N": Mã Đỏ (傌 hoặc 馬)
  + "R": Xe Đỏ (俥 hoặc 車)
  + "C": Pháo Đỏ (炮)
  + "P": Tốt Đỏ (兵)
- Quân ĐEN (chữ đen/xanh/tối màu, thường ở nửa trên) dùng chữ in thường:
  + "k": Tướng Đen (將)
  + "a": Sĩ Đen (士)
  + "b": Tượng Đen (象)
  + "n": Mã Đen (馬)
  + "r": Xe Đen (車)
  + "c": Pháo Đen (砲)
  + "p": Tốt Đen (卒)

Yêu cầu đầu ra:
- Trả về DUY NHẤT một đối tượng JSON hợp lệ (không giải thích, không bọc trong markdown) theo mẫu:
{"valid": true, "pieces": [{"r": 0, "c": 4, "p": "k"}, {"r": 9, "c": 4, "p": "K"}]}
- Nếu ảnh không phải bàn cờ tướng hoặc không nhìn rõ quân cờ, trả về: {"valid": false, "pieces": [{"r": 0, "c": 0, "p": ""}]}
''';

  /// Phân tích phản hồi JSON từ Gemini API và chuyển thành chuỗi FEN.
  static String? parseResponseToFen(String responseBody) {
    final data = jsonDecode(responseBody);
    final candidates = data['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) return null;

    final firstCandidate = candidates.first as Map<String, dynamic>;
    final content = firstCandidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    if (parts == null || parts.isEmpty) return null;

    final firstPart = parts.first as Map<String, dynamic>;
    final rawText = (firstPart['text'] as String?)?.trim() ?? '';
    if (rawText.isEmpty) return null;

    final cleanedJson = rawText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final parsed = jsonDecode(cleanedJson) as Map<String, dynamic>;
    if (parsed['valid'] != true) return null;

    final pieces = parsed['pieces'] as List?;
    if (pieces == null || pieces.isEmpty) return null;

    final grid = List.generate(10, (_) => List<String?>.filled(9, null));

    for (final item in pieces) {
      if (item is! Map) continue;
      final r = item['r'];
      final c = item['c'];
      final p = item['p']?.toString().trim();
      if (r is int &&
          c is int &&
          r >= 0 &&
          r < 10 &&
          c >= 0 &&
          c < 9 &&
          p != null &&
          _allowedPieces.contains(p)) {
        grid[r][c] = p;
      }
    }

    return _gridToFen(grid);
  }

  static String _gridToFen(List<List<String?>> grid) {
    final rows = <String>[];
    for (int r = 0; r < 10; r++) {
      final buffer = StringBuffer();
      int emptyCount = 0;
      for (int c = 0; c < 9; c++) {
        final piece = grid[r][c];
        if (piece == null) {
          emptyCount++;
        } else {
          if (emptyCount > 0) {
            buffer.write(emptyCount);
            emptyCount = 0;
          }
          buffer.write(piece);
        }
      }
      if (emptyCount > 0) {
        buffer.write(emptyCount);
      }
      rows.add(buffer.toString());
    }
    return '${rows.join('/')} w - - 0 1';
  }
}
