import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:xiangqi_flutter/core/utils/ucci_converter.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/engine/jieqi_fen_converter.dart';
import 'package:xiangqi_flutter/engine/jieqi_repetition_helper.dart';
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
      final res = await rx.first.timeout(
        const Duration(seconds: 30),
        onTimeout: () => 'TIMEOUT',
      );
      rx.close();
      if (res is SendPort) {
        _workerPort = res;
        debugPrint('[JIEQI] C++ Fairy-Stockfish ready!');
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
    List<String> fenHistory = const [],
  }) async {
    await _ensureInitialized();
    if (_failed || _workerPort == null) {
      debugPrint('[JIEQI] Engine failed or null port!');
      return null;
    }

    final jieqiFen = JieqiFenConverter.boardToJieqiFen(board, side);
    final (int? depth, int timeMs, int skill) = switch (difficulty) {
      AiDifficulty.beginner => (2, 200, 1),
      AiDifficulty.easy => (4, 450, 5),
      AiDifficulty.medium => (7, 900, 11),
      AiDifficulty.hard => (null, 1800, 17),
      AiDifficulty.master => (null, 3000, 20),
    };

    final rx = ReceivePort();
    _workerPort!.send({
      'replyPort': rx.sendPort,
      'fen': jieqiFen,
      'maxTimeMs': timeMs,
      'depth': depth,
      'skill': skill,
      'isNewGame': fenHistory.length <= 1,
      'searchMoves': fenHistory.length >= 3 ? JieqiRepetitionHelper.getNonRepeatingFairyUciMoves(board, side, fenHistory) : const <String>[],
    });

    final ucci = await rx.first
        .timeout(
          Duration(milliseconds: timeMs + 15000),
          onTimeout: () => null,
        )
        .then((v) => v as String?);
    rx.close();

    if (ucci == null || ucci.length < 4 || ucci == '0000' || ucci == '(none)') {
      return null;
    }
    final clean = ucci.trim().split(RegExp(r'\s+'))[0].toLowerCase();
    return UcciConverter.fairyUciToMove(clean);
  }

  static void _isolateMain(SendPort initReply) {
    try {
      final lib = Platform.isAndroid
          ? DynamicLibrary.open('libjieqi_engine.so')
          : (Platform.isIOS
                ? DynamicLibrary.open('jieqi_engine.framework/jieqi_engine')
                : DynamicLibrary.process());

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

      sendCmd('uci');
      while (readLine().trim() != 'uciok') {}
      sendCmd('setoption name UCI_Variant value jieqi');
      sendCmd('setoption name Threads value 4');
      sendCmd('setoption name Hash value 128');
      sendCmd('isready');
      while (readLine().trim() != 'readyok') {}

      final cmdPort = ReceivePort();
      initReply.send(cmdPort.sendPort);

      cmdPort.listen((dynamic msg) {
        final req = msg as Map<String, dynamic>;
        if (req['resetOnly'] == true) { sendCmd('ucinewgame'); return; }
        final reply = req['replyPort'] as SendPort;
        if (req['isNewGame'] == true) sendCmd('ucinewgame');
        sendCmd('setoption name Skill Level value ${req['skill']}');
        sendCmd('position fen ${req['fen']}');
        final depth = req['depth'];
        sendCmd(depth != null ? 'go movetime ${req['maxTimeMs']} depth $depth' : 'go movetime ${req['maxTimeMs']}');
        while (true) {
          final line = readLine().trim();
          if (line.startsWith('bestmove')) {
            final parts = line.split(' ');
            reply.send(parts.length >= 2 ? parts[1] : null);
            break;
          }
        }
      });
    } catch (e) { initReply.send('ERR: $e'); }
  }
}
