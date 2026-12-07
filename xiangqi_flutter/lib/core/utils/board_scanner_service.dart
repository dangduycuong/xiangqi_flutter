import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:xiangqi_flutter/core/services/scanner/board_image_cropper.dart';
import 'package:xiangqi_flutter/core/services/scanner/gemini_board_parser.dart';

class BoardScannerService {
  final BoardImageCropper _imageCropper = BoardImageCropper();

  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _model = 'gemini-3.5-flash-lite';

  Future<String?> scanBoardFromImage(ImageSource source) async {
    try {
      final croppedFile = await _imageCropper.pickAndCropBoard(source);
      if (croppedFile == null) return null;

      final bytes = await croppedFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      return await _analyzeBoardWithGemini(base64Image, 'image/jpeg');
    } catch (e) {
      debugPrint('Lỗi khi quét ảnh bàn cờ qua Gemini: $e');
      rethrow;
    }
  }

  Future<String?> _analyzeBoardWithGemini(
    String base64Image,
    String mimeType,
  ) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'Chưa cấu hình GEMINI_API_KEY trong biến môi trường (--dart-define-from-file=.env.json)',
      );
    }

    final host =
        'generativelanguage.'
        'googleapis.com';
    final path = '/v1beta/models/$_model:generateContent';
    final uri = Uri.https(host, path);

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
                  {'text': GeminiBoardParser.prompt},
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
      throw Exception(
        'Lỗi Gemini API (${response.statusCode}): ${response.body}',
      );
    }

    return GeminiBoardParser.parseResponseToFen(response.body);
  }

  void dispose() {}
}
