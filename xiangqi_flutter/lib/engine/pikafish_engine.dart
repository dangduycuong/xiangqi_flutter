import 'dart:async';
import 'dart:convert';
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

typedef PikafishInitNative = Void Function(Pointer<Utf8> workingDir);
typedef PikafishInitDart = void Function(Pointer<Utf8> workingDir);

typedef PikafishSendNative = Void Function(Pointer<Utf8> command);
typedef PikafishSendDart = void Function(Pointer<Utf8> command);

typedef PikafishReadLineNative = Pointer<Utf8> Function();
typedef PikafishReadLineDart = Pointer<Utf8> Function();

typedef DynamicMap = Map<String, dynamic>;
typedef StringList = List<String>;
typedef DynamicList = List<dynamic>;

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
    await Isolate.spawn(_pikafishIsolateMain, {
      'sendPort': receivePort.sendPort,
      'nnuePath': nnueFile.path,
    });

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

    final bestMoveUcci = await responsePort.first
        .timeout(
          Duration(milliseconds: difficulty.maxTimeMs + 2500),
          onTimeout: () => null,
        )
        .then((val) => val as String?);
    responsePort.close();

    if (bestMoveUcci == null || bestMoveUcci.length < 4) {
      return null;
    }

    final cleanMove = bestMoveUcci.trim().substring(0, 4).toLowerCase();
    if (!RegExp(r'^[a-i][0-9][a-i][0-9]$').hasMatch(cleanMove)) {
      return null;
    }

    return FenHelper.ucciToMove(cleanMove);
  }

  /// Suy ra danh sách nước đi UCCI từ lịch sử FEN để Pikafish nhận diện lặp nước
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

  static void _pikafishIsolateMain(DynamicMap initArgs) {
    final SendPort initReplyPort = initArgs['sendPort'];
    final String nnuePath = initArgs['nnuePath'];

    final DynamicLibrary lib = Platform.isAndroid
        ? DynamicLibrary.open('libpikafish.so')
        : DynamicLibrary.process();

    final pikafishInit = lib
        .lookupFunction<PikafishInitNative, PikafishInitDart>('pikafish_init');
    final pikafishSend = lib
        .lookupFunction<PikafishSendNative, PikafishSendDart>('pikafish_send');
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
      final DynamicMap req = message;
      final SendPort replyPort = req['replyPort'];
      final String fen = req['fen'];
      final StringList fenHistory = (req['fenHistory'] as List).cast<String>();
      final int skillLevel = req['skillLevel'];
      final int maxTimeMs = req['maxTimeMs'];

      final currentInitialFen = fenHistory.isNotEmpty ? fenHistory.first : fen;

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

      if (fenHistory.length >= 3) {
        final nonRepeatingMoves = _getNonRepeatingUcciMoves(fen, fenHistory);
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
  }
}
