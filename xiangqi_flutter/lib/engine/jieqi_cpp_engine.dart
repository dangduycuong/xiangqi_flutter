import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/jieqi_fen_converter.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

typedef _JieqiInitNative = Void Function(Pointer<Utf8> workingDir);
typedef _JieqiInitDart = void Function(Pointer<Utf8> workingDir);
typedef _JieqiSendNative = Void Function(Pointer<Utf8> command);
typedef _JieqiSendDart = void Function(Pointer<Utf8> command);
typedef _JieqiReadLineNative = Pointer<Utf8> Function();
typedef _JieqiReadLineDart = Pointer<Utf8> Function();

class JieqiCppEngine {
  static SendPort? _workerPort;
  static Completer<void>? _initCompleter;
  static bool _failed = false;

  static void clearCache() {
    if (_workerPort != null && !_failed) {
      _workerPort!.send({"resetOnly": true});
    }
  }

  static Future<void> _ensureInitialized() async {
    if (_workerPort != null || _failed) return;
    if (_initCompleter != null) return _initCompleter!.future;

    _initCompleter = Completer<void>();
    try {
      final rx = ReceivePort();
      await Isolate.spawn(_isolateMain, rx.sendPort);
      final res = await rx.first.timeout(const Duration(seconds: 15), onTimeout: () => null);
      rx.close();
      if (res is SendPort) {
        _workerPort = res;
      } else {
        _failed = true;
        debugPrint('JieqiCppEngine init failed: $res');
      }
    } catch (e) {
      _failed = true;
      debugPrint('JieqiCppEngine exception: $e');
    } finally {
      if (!_initCompleter!.isCompleted) _initCompleter!.complete();
    }
  }

  static Future<Move?> getBestMove({
    required List<Piece?> board,
    required Side side,
    required AiDifficulty difficulty,
    bool isNewGame = false,
  }) async {
    await _ensureInitialized();
    if (_failed || _workerPort == null) { debugPrint("[JIEQI] Engine failed or null port!"); return null; }

    final jieqiFen = JieqiFenConverter.boardToJieqiFen(board, side);
    final depth = switch (difficulty) {
      AiDifficulty.beginner => 2,
      AiDifficulty.easy => 3,
      AiDifficulty.medium => 5,
      AiDifficulty.hard => 11,
      AiDifficulty.master => 14,
    };

    final rx = ReceivePort();
    _workerPort!.send({
      'replyPort': rx.sendPort,
      'fen': jieqiFen,
      'maxTimeMs': difficulty.maxTimeMs,
      'depth': depth,
      'isNewGame': isNewGame,
    });

    final ucci = await rx.first
        .timeout(Duration(milliseconds: difficulty.maxTimeMs + 15000), onTimeout: () => null)
        .then((v) => v as String?);
    rx.close();

    if (ucci == null || ucci.length < 4 || ucci == '0000' || ucci == '(none)') return null;
    final clean = ucci.trim().split(RegExp(r'\s+'))[0].toLowerCase();
    final m = RegExp(r'^([a-i])(10|[1-9])([a-i])(10|[1-9])$').firstMatch(clean);
    if (m == null) return null;
    final fromCol = m.group(1)!.codeUnitAt(0) - 'a'.codeUnitAt(0);
    final fromRow = 10 - int.parse(m.group(2)!);
    final toCol = m.group(3)!.codeUnitAt(0) - 'a'.codeUnitAt(0);
    final toRow = 10 - int.parse(m.group(4)!);
    return Move(from: fromRow * 9 + fromCol, to: toRow * 9 + toCol);
  }

  static void _isolateMain(SendPort initReply) {
    try {
      print("[JIEQI-ISO] 1. Opening library... exe=${Platform.resolvedExecutable}");
      final lib = Platform.isAndroid
          ? DynamicLibrary.open('libjieqi_engine.so')
          : (Platform.isIOS ? DynamicLibrary.open('jieqi_engine.framework/jieqi_engine') : DynamicLibrary.process());
      print("[JIEQI-ISO] 2. Library opened!");

      final initFn = lib.lookupFunction<_JieqiInitNative, _JieqiInitDart>('jieqi_init');
      final sendFn = lib.lookupFunction<_JieqiSendNative, _JieqiSendDart>('jieqi_send');
      final readFn = lib.lookupFunction<_JieqiReadLineNative, _JieqiReadLineDart>('jieqi_read_line');

      void sendCmd(String cmd) {
        final ptr = '$cmd\n'.toNativeUtf8();
        sendFn(ptr);
        malloc.free(ptr);
      }

      String readLine() {
        final ptr = readFn();
        if (ptr == nullptr) return '';
        final bytes = <int>[];
        final raw = ptr.cast<Uint8>();
        for (int i = 0; i < 1024 && raw[i] != 0; i++) {
          if (raw[i] >= 32 && raw[i] <= 126) bytes.add(raw[i]);
        }
        return utf8.decode(bytes, allowMalformed: true);
      }

      final emptyDir = ''.toNativeUtf8();
      initFn(emptyDir);
      malloc.free(emptyDir);

      print("[JIEQI-ISO] 3. Sending uci...");
      sendCmd('uci');
      while (true) {
        final l = readLine().trim();
        print("[JIEQI-ISO] uci line: $l");
        if (l == 'uciok') break;
      }
      sendCmd('setoption name UCI_Variant value jieqi');
      sendCmd('setoption name Threads value 2');
      sendCmd('setoption name Hash value 64');
      sendCmd('isready');
      while (true) {
        final l = readLine().trim();
        print("[JIEQI-ISO] ready line: $l");
        if (l == 'readyok') break;
      }
      print("[JIEQI-ISO] 4. Ready!");

      final cmdPort = ReceivePort();
      initReply.send(cmdPort.sendPort);

      cmdPort.listen((dynamic msg) {
        final req = msg as Map<String, dynamic>;
        if (req['resetOnly'] == true) {
          sendCmd('ucinewgame');
          return;
        }
        final reply = req['replyPort'] as SendPort;
        if (req['isNewGame'] == true) sendCmd('ucinewgame');
        sendCmd('position fen ${req['fen']}');
        sendCmd('go movetime ${req['maxTimeMs']} depth ${req['depth']}');

        String? best;
        while (true) {
          final line = readLine().trim();
          debugPrint("[JIEQI] RECV: \$line"); if (line.startsWith('bestmove')) {
            final parts = line.split(' ');
            if (parts.length >= 2) best = parts[1];
            break;
          }
        }
        reply.send(best);
      });
    } catch (e) {
      initReply.send('ERR: $e');
    }
  }
}
