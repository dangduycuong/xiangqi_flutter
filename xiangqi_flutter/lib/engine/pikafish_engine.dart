import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

// Định nghĩa chữ ký 3 hàm C++ trong ffi_bridge.cpp
typedef _PikafishInitNative = Void Function(Pointer<Utf8> workingDir);
typedef _PikafishInitDart = void Function(Pointer<Utf8> workingDir);

typedef _PikafishSendNative = Void Function(Pointer<Utf8> command);
typedef _PikafishSendDart = void Function(Pointer<Utf8> command);

typedef _PikafishReadLineNative = Pointer<Utf8> Function();
typedef _PikafishReadLineDart = Pointer<Utf8> Function();

class PikafishEngine implements XiangqiEngine {
  SendPort? _workerSendPort;
  Completer<void>? _initCompleter;

  /// Khởi tạo Worker Isolate chạy độc lập để C++ không bao giờ làm đơ giao diện
  Future<void> _ensureInitialized() async {
    if (_workerSendPort != null) return;
    if (_initCompleter != null) return _initCompleter!.future;

    _initCompleter = Completer<void>();

    // 1. Copy file pikafish.nnue từ assets ra thư mục Documents của thiết bị (chỉ làm 1 lần)
    final appDir = await getApplicationDocumentsDirectory();
    final engineDir = Directory('${appDir.path}/pikafish_data');
    if (!await engineDir.exists()) {
      await engineDir.create(recursive: true);
    }

    final nnueFile = File('${engineDir.path}/pikafish.nnue');
    if (!await nnueFile.exists()) {
      final byteData = await rootBundle.load('assets/engine/pikafish.nnue');
      await nnueFile.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        flush: true,
      );
    }

    // 2. Tạo Isolate riêng cho Pikafish C++
    final receivePort = ReceivePort();
    await Isolate.spawn(_pikafishIsolateMain, [
      receivePort.sendPort,
      engineDir.path,
    ]);

    _workerSendPort = await receivePort.first as SendPort;
    _initCompleter!.complete();
  }

  @override
  Future<Move?> getBestMove(
    String fen,
    AiDifficulty difficulty, {
    List<String> fenHistory = const [],
  }) async {
    await _ensureInitialized();

    final responsePort = ReceivePort();
    _workerSendPort!.send({
      'replyPort': responsePort.sendPort,
      'fen': fen,
      'fenHistory': fenHistory,
      'skillLevel': difficulty.skillLevel,
      'maxTimeMs': difficulty.maxTimeMs,
    });

    final bestMoveUcci = await responsePort.first as String?;
    if (bestMoveUcci == null ||
        bestMoveUcci.length < 4 ||
        bestMoveUcci == '(none)') {
      return null;
    }

    return FenHelper.ucciToMove(bestMoveUcci.substring(0, 4));
  }

  /// Hàm chạy bên trong Worker Isolate
  static void _pikafishIsolateMain(List<dynamic> args) {
    final SendPort mainSendPort = args[0];
    final String workingDir = args[1];

    // Nạp thư viện C++ tương ứng với hệ điều hành
    final DynamicLibrary lib = Platform.isAndroid
        ? DynamicLibrary.open('libpikafish.so')
        : DynamicLibrary.process(); // iOS / iPadOS biên dịch tĩnh vào app

    final initFn = lib.lookupFunction<_PikafishInitNative, _PikafishInitDart>(
      'pikafish_init',
    );
    final sendFn = lib.lookupFunction<_PikafishSendNative, _PikafishSendDart>(
      'pikafish_send',
    );
    final readLineFn = lib
        .lookupFunction<_PikafishReadLineNative, _PikafishReadLineDart>(
          'pikafish_read_line',
        );

    void sendCmd(String cmd) {
      final ptr = cmd.toNativeUtf8();
      sendFn(ptr);
      malloc.free(ptr);
    }

    String readLine() {
      final ptr = readLineFn();
      return ptr.toDartString();
    }

    // Khởi động C++ engine với đường dẫn chứa pikafish.nnue
    final dirPtr = workingDir.toNativeUtf8();
    initFn(dirPtr);
    malloc.free(dirPtr);

    // Chờ engine báo sẵn sàng UCI
    sendCmd('uci');
    while (true) {
      final line = readLine();
      if (line.trim() == 'uciok') break;
    }

    // Gán đường dẫn file mạng nơ-ron NNUE
    sendCmd('setoption name EvalFile value $workingDir/pikafish.nnue');
    sendCmd('isready');
    while (true) {
      final line = readLine();
      if (line.trim() == 'readyok') break;
    }

    final commandPort = ReceivePort();
    mainSendPort.send(commandPort.sendPort);

    int lastSkillLevel = -1;

    commandPort.listen((dynamic message) {
      final Map<String, dynamic> req = message;
      final SendPort replyPort = req['replyPort'];
      final String fen = req['fen'];
      final int skillLevel = req['skillLevel'];
      final int maxTimeMs = req['maxTimeMs'];

      // Cập nhật cấp độ sức mạnh nếu người dùng vừa đổi cấp
      if (skillLevel != lastSkillLevel) {
        sendCmd('setoption name Skill Level value $skillLevel');
        sendCmd('isready');
        while (true) {
          if (readLine().trim() == 'readyok') break;
        }
        lastSkillLevel = skillLevel;
      }

      // Gửi thế cờ hiện tại và ra lệnh tính toán
      sendCmd('position fen $fen');
      sendCmd('go movetime $maxTimeMs');

      String? bestMove;
      while (true) {
        final line = readLine().trim();
        if (line.startsWith('bestmove')) {
          final parts = line.split(' ');
          if (parts.length >= 2) {
            bestMove = parts[1];
          }
          break;
        }
      }

      replyPort.send(bestMove);
    });
  }
}
