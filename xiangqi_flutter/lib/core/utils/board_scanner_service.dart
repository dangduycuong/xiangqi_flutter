import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class BoardScannerService {
  final ImagePicker _picker = ImagePicker();

  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static const String _model = 'gemini-3.5-flash-lite';

  Future<String?> scanBoardFromImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );

      if (pickedFile == null) return null;

      if (Platform.isIOS && source == ImageSource.camera) {
        await Future.delayed(const Duration(milliseconds: 600));
      }

      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Căn chỉnh khung bàn cờ',
            toolbarColor: const Color(0xFF5D4037),
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: 'Căn chỉnh khung bàn cờ',
            doneButtonTitle: 'Xong',
            cancelButtonTitle: 'Hủy',
            aspectRatioLockEnabled: false,
            embedInNavigationController: true,
          ),
        ],
      );

      if (croppedFile == null) return null;

      final bytes = await File(croppedFile.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      return await _analyzeBoardWithGemini(base64Image, 'image/jpeg');
    } catch (e) {
      debugPrint('Lỗi khi quét ảnh bàn cờ qua Gemini: \$e');
      rethrow;
    }
  }

  Future<String?> _analyzeBoardWithGemini(
    String base64Image,
    String mimeType,
  ) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'Chưa cấu hình Gemini API Key trong board_scanner_service.dart',
      );
    }

    final host =
        'generativelanguage.'
        'googleapis.com';
    final path = '/v1beta/models/$_model:generateContent';

    final uri = Uri.https(host, path);

    const prompt = '''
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
- Trả về DUY NHẤT một đối tượng JSON hợp lệ (không giải thích, không bọc trong markdown ```) theo mẫu:
{"valid": true, "pieces": [{"r": 0, "c": 4, "p": "k"}, {"r": 9, "c": 4, "p": "K"}]}
- Nếu ảnh không phải bàn cờ tướng hoặc không nhìn rõ quân cờ, trả về: {"valid": false, "pieces": [{"r": 0, "c": 0, "p": ""}]}
''';

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                  {
                    'inline_data': {'mime_type': mimeType, 'data': base64Image},
                  },
                ],
              },
            ],
            'generationConfig': {
              'temperature': 0.0,
              'maxOutputTokens': 1024,
              'responseMimeType': 'application/json',
            },
          }),
        )
        .timeout(
          const Duration(seconds: 25),
          onTimeout: () => throw TimeoutException(
            'Kết nối tới Gemini quá thời gian (25 giây). Vui lòng thử lại.',
          ),
        );

    if (response.statusCode != 200) {
      final code = response.statusCode.toString();
      final body = response.body;
      throw Exception('Lỗi Gemini API ($code): $body');
    }

    final data = jsonDecode(response.body);
    final candidates = data['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) return null;

    final firstCandidate = candidates.first as Map<String, dynamic>;
    final content = firstCandidate['content'] as Map<String, dynamic>;
    final parts = content['parts'] as List;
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
    const allowedPieces = {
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
          allowedPieces.contains(p)) {
        grid[r][c] = p;
      }
    }

    final List<String> rows = List.empty(growable: true);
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

  void dispose() {}
}
