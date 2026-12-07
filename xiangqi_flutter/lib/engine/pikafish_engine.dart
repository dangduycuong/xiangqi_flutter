import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/engine/pikafish_fallback_helper.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

typedef PikafishInitNative = Void Function(Pointer<Utf8> workingDir);
typedef PikafishInitDart = void Function(Pointer<Utf8> workingDir);
typedef PikafishSendNative = Void Function(Pointer<Utf8> command);
typedef PikafishSendDart = void Function(Pointer<Utf8> command);
typedef PikafishReadLineNative = Pointer<Utf8> Function();
typedef PikafishReadLineDart = Pointer<Utf8> Function();

class PikafishEngine implements XiangqiEngine {
  SendPort? _workerSendPort;
  Completer<void>? _initCompleter;
  bool _engineFailed = false;

  Future<void> _ensureInitialized() async {
    if (_workerSendPort != null || _engineFailed) return;
    if (_initCompleter != null) return _initCompleter!.future;

    _initCompleter = Completer<void>();

    try {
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

      final receivePort = ReceivePort();
      await Isolate.spawn(_pikafishIsolateMain, {
        'sendPort': receivePort.sendPort,
        'nnuePath': nnueFile.path,
      });

      final initResult = await receivePort.first.timeout(
        const Duration(seconds: 5),
        onTimeout: () => null,
      );
      receivePort.close();

      if (initResult is SendPort) {
        _workerSendPort = initResult;
      } else {
        _engineFailed = true;
        debugPrint('Pikafish init failed: $initResult');
      }
    } catch (e) {
      _engineFailed = true;
      debugPrint('Pikafish exception during init: $e');
    } finally {
      if (!_initCompleter!.isCompleted) {
        _initCompleter!.complete();
      }
    }
  }

  @override
  Future<Move?> getBestMove(
    String fen,
    AiDifficulty difficulty, {
    List<String> fenHistory = const [],
  }) async {
    await _ensureInitialized();

    if (_engineFailed || _workerSendPort == null) {
      return PikafishFallbackHelper.getFallbackMove(fen, fenHistory);
    }

    final responsePort = ReceivePort();
    _workerSendPort!.send({
      'replyPort': responsePort.sendPort,
      'fen': fen,
      'fenHistory': fenHistory,
      'skillLevel': difficulty.skillLevel,
      'maxTimeMs': difficulty.maxTimeMs,
    });

    final bestMoveUcci = await responsePort.first
        .timeout(
          Duration(milliseconds: difficulty.maxTimeMs + 2500),
          onTimeout: () => null,
        )
        .then((val) => val as String?);
    responsePort.close();

    if (bestMoveUcci == null || bestMoveUcci.length < 4) {
      return PikafishFallbackHelper.getFallbackMove(fen, fenHistory);
    }

    final cleanMove = bestMoveUcci.trim().substring(0, 4).toLowerCase();
    if (!RegExp(r'^[a-i][0-9][a-i][0-9]$').hasMatch(cleanMove)) {
      return PikafishFallbackHelper.getFallbackMove(fen, fenHistory);
    }

    return FenHelper.ucciToMove(cleanMove);
  }

  static void _pikafishIsolateMain(Map<String, dynamic> initArgs) {
    final SendPort initReplyPort = initArgs['sendPort'];
    final String nnuePath = initArgs['nnuePath'];

    try {
      final DynamicLibrary lib = Platform.isAndroid
          ? DynamicLibrary.open('libpikafish.so')
          : DynamicLibrary.process();

      final pikafishInit = lib
          .lookupFunction<PikafishInitNative, PikafishInitDart>(
            'pikafish_init',
          );
      final pikafishSend = lib
          .lookupFunction<PikafishSendNative, PikafishSendDart>(
            'pikafish_send',
          );
      final pikafishReadLine = lib
          .lookupFunction<PikafishReadLineNative, PikafishReadLineDart>(
            'pikafish_read_line',
          );

      void sendCmd(String cmd) {
        final ptr = '$cmd\n'.toNativeUtf8();
        pikafishSend(ptr);
        malloc.free(ptr);
      }

      String readLine() {
        final ptr = pikafishReadLine();
        if (ptr == nullptr) return '';

        final bytePtr = ptr.cast<Uint8>();
        final bytes = <int>[];
        int offset = 0;
        while (offset < 4096) {
          final byte = bytePtr[offset];
          if (byte == 0) break;
          if (byte >= 32 && byte <= 126) {
            bytes.add(byte);
          }
          offset++;
        }
        return utf8.decode(bytes, allowMalformed: true);
      }

      final dirPtr = File(nnuePath).parent.path.toNativeUtf8();
      pikafishInit(dirPtr);
      malloc.free(dirPtr);

      sendCmd('uci');
      while (true) {
        if (readLine().trim() == 'uciok') break;
      }

      sendCmd('setoption name EvalFile value $nnuePath');

      sendCmd('isready');
      while (true) {
        if (readLine().trim() == 'readyok') break;
      }

      final commandPort = ReceivePort();
      initReplyPort.send(commandPort.sendPort);

      int lastSkillLevel = -1;
      String lastInitialFen = '';

      commandPort.listen((dynamic message) {
        final Map<String, dynamic> req = message;
        final SendPort replyPort = req['replyPort'];
        final String fen = req['fen'];
        final List<String> fenHistory = (req['fenHistory'] as List)
            .cast<String>();
        final int skillLevel = req['skillLevel'];
        final int maxTimeMs = req['maxTimeMs'];

        final currentInitialFen = fenHistory.isNotEmpty
            ? fenHistory.first
            : fen;

        if (currentInitialFen != lastInitialFen || fenHistory.length <= 1) {
          sendCmd('ucinewgame');
          sendCmd('isready');
          while (true) {
            if (readLine().trim() == 'readyok') break;
          }
          lastInitialFen = currentInitialFen;
        }

        if (skillLevel != lastSkillLevel) {
          sendCmd('setoption name Skill Level value $skillLevel');
          sendCmd('isready');
          while (true) {
            if (readLine().trim() == 'readyok') break;
          }
          lastSkillLevel = skillLevel;
        }

        if (fenHistory.length >= 2) {
          final ucciMoves = PikafishFallbackHelper.extractUcciMoves(fenHistory);
          if (ucciMoves.length == fenHistory.length - 1) {
            sendCmd(
              'position fen ${fenHistory.first} moves ${ucciMoves.join(' ')}',
            );
          } else {
            sendCmd('position fen $fen');
          }
        } else {
          sendCmd('position fen $fen');
        }

        if (fenHistory.length >= 3) {
          final nonRepeatingMoves =
              PikafishFallbackHelper.getNonRepeatingUcciMoves(fen, fenHistory);
          if (nonRepeatingMoves.isNotEmpty) {
            sendCmd(
              'go movetime $maxTimeMs searchmoves ${nonRepeatingMoves.join(' ')}',
            );
          } else {
            sendCmd('go movetime $maxTimeMs');
          }
        } else {
          sendCmd('go movetime $maxTimeMs');
        }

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
    } catch (e) {
      initReplyPort.send('ERROR: $e');
    }
  }
}
