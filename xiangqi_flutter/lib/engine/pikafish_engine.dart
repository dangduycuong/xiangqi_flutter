import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

typedef _PikafishInitNative = Void Function(Pointer<Utf8> workingDir);
typedef _PikafishInitDart = void Function(Pointer<Utf8> workingDir);

typedef _PikafishSendNative = Void Function(Pointer<Utf8> command);
typedef _PikafishSendDart = void Function(Pointer<Utf8> command);

typedef _PikafishReadLineNative = Pointer<Utf8> Function();
typedef _PikafishReadLineDart = Pointer<Utf8> Function();

typedef StringList = List<String>;
typedef DynamicList = List<dynamic>;
typedef DynamicMap = Map<String, dynamic>;

class PikafishEngine implements XiangqiEngine {
  SendPort? _workerSendPort;
  Completer<void>? _initCompleter;

  Future<void> _ensureInitialized() async {
    if (_workerSendPort != null) return;
    if (_initCompleter != null) return _initCompleter!.future;

    _initCompleter = Completer<void>();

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
    StringList fenHistory = const [],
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

  /// Suy ra danh sách nước đi UCCI từ lịch sử FEN để Pikafish nhận diện lặp nước (trường chiếu)
  static StringList _extractUcciMoves(StringList fenHistory) {
    final moves = <String>[];
    for (int i = 0; i < fenHistory.length - 1; i++) {
      final b1 = FenHelper.fenToBoard(fenHistory[i]);
      final b2 = FenHelper.fenToBoard(fenHistory[i + 1]);
      int? fromIdx;
      int? toIdx;

      for (int sq = 0; sq < 90; sq++) {
        if (b1[sq] != null && b2[sq] == null) {
          fromIdx = sq;
        } else if (b1[sq] != b2[sq] && b2[sq] != null) {
          toIdx = sq;
        }
      }

      if (fromIdx != null && toIdx != null) {
        moves.add(FenHelper.moveToUcci(Move(from: fromIdx, to: toIdx)));
      }
    }
    return moves;
  }

  /// Lọc danh sách các nước đi hợp lệ KHÔNG làm lặp lại hình cờ cũ
  static StringList _getNonRepeatingUcciMoves(
    String currentFen,
    StringList fenHistory,
  ) {
    final board = FenHelper.fenToBoard(currentFen);
    final turn = FenHelper.getTurnFromFen(currentFen);
    final nextSide = turn == Side.red ? Side.black : Side.red;

    final seenBoards = fenHistory.map((f) => f.split(' ')[0]).toSet();
    final safeMoves = <String>[];

    for (int from = 0; from < 90; from++) {
      final p = board[from];
      if (p != null && p.side == turn) {
        final targets = MoveValidator.getValidMoves(board, from);
        for (final to in targets) {
          final nextBoard = [...board];
          nextBoard[to] = nextBoard[from];
          nextBoard[from] = null;

          final nextBoardPart = FenHelper.boardToFen(
            nextBoard,
            nextSide,
          ).split(' ')[0];
          if (!seenBoards.contains(nextBoardPart)) {
            safeMoves.add(FenHelper.moveToUcci(Move(from: from, to: to)));
          }
        }
      }
    }
    return safeMoves;
  }

  static void _pikafishIsolateMain(DynamicList args) {
    final SendPort mainSendPort = args[0];
    final String workingDir = args[1];

    final DynamicLibrary lib = Platform.isAndroid
        ? DynamicLibrary.open('libpikafish.so')
        : DynamicLibrary.process();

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

    final dirPtr = workingDir.toNativeUtf8();
    initFn(dirPtr);
    malloc.free(dirPtr);

    sendCmd('uci');
    while (true) {
      if (readLine().trim() == 'uciok') break;
    }

    sendCmd('setoption name EvalFile value $workingDir/pikafish.nnue');
    sendCmd('isready');
    while (true) {
      if (readLine().trim() == 'readyok') break;
    }

    final commandPort = ReceivePort();
    mainSendPort.send(commandPort.sendPort);

    int lastSkillLevel = -1;

    commandPort.listen((dynamic message) {
      final DynamicMap req = message;
      final SendPort replyPort = req['replyPort'];
      final String fen = req['fen'];
      final StringList fenHistory = (req['fenHistory'] as List).cast<String>();
      final int skillLevel = req['skillLevel'];
      final int maxTimeMs = req['maxTimeMs'];

      if (skillLevel != lastSkillLevel) {
        sendCmd('setoption name Skill Level value $skillLevel');
        sendCmd('isready');
        while (true) {
          if (readLine().trim() == 'readyok') break;
        }
        lastSkillLevel = skillLevel;
      }

      // 1. Gửi toàn bộ chuỗi nước đi từ đầu ván để Pikafish tự phát hiện trường chiếu
      if (fenHistory.length >= 2) {
        final ucciMoves = _extractUcciMoves(fenHistory);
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

      // 2. Giới hạn searchmoves vào các nước KHÔNG lặp lại hình cờ cũ (chống chiếu dai 100%)
      final nonRepeatingMoves = _getNonRepeatingUcciMoves(fen, fenHistory);
      if (nonRepeatingMoves.isNotEmpty) {
        sendCmd(
          'go movetime $maxTimeMs searchmoves ${nonRepeatingMoves.join(' ')}',
        );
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
  }
}
