import 'dart:isolate';
import 'dart:math';

import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';

class _TTEntry {
  final int depth;
  final int score;
  final int flag; // 0: EXACT, 1: LOWERBOUND (Alpha), 2: UPPERBOUND (Beta)
  final Move? bestMove;

  _TTEntry({
    required this.depth,
    required this.score,
    required this.flag,
    this.bestMove,
  });
}

class _SearchAbortedException implements Exception {}

class DartAiEngine implements XiangqiEngine {
  @override
  Future<Move?> getBestMove(
    String fen,
    AiDifficulty difficulty, {
    List<String> fenHistory = const [],
  }) async {
    return await Isolate.run(
      () => _ProSearchWorker(
        fen: fen,
        maxDepth: difficulty.depth,
        maxTimeMs: difficulty.maxTimeMs,
        fenHistory: fenHistory,
      ).search(),
    );
  }
}

class _ProSearchWorker {
  final String fen;
  final int maxDepth;
  final int maxTimeMs;
  final List<String> fenHistory;

  final Stopwatch _stopwatch = Stopwatch();
  final Map<String, _TTEntry> _tt = {};
  int _nodesSearched = 0;

  static const int _inf = 999999;
  static const int _mateScore = 100000;

  _ProSearchWorker({
    required this.fen,
    required this.maxDepth,
    required this.maxTimeMs,
    required this.fenHistory,
  });

  Move? search() {
    // 1. Tra cứu Sách khai cuộc mở rộng (10 nước đầu)
    if (maxDepth >= 3 && fenHistory.length < 12) {
      final bookMove = _getOpeningBookMove(fen);
      if (bookMove != null) {
        final board = FenHelper.fenToBoard(fen);
        final valid = MoveValidator.getValidMoves(board, bookMove.from);
        if (valid.contains(bookMove.to)) {
          return bookMove;
        }
      }
    }

    final board = FenHelper.fenToBoard(fen);
    final aiSide = FenHelper.getTurnFromFen(fen);
    final rootMoves = _generateAllValidMoves(board, aiSide);

    if (rootMoves.isEmpty) return null;
    if (rootMoves.length == 1) return rootMoves.first;

    final seenPositions = fenHistory.map((f) {
      final parts = f.split(' ');
      return '${parts[0]} ${parts[1]}';
    }).toSet();

    _stopwatch.start();
    Move? bestMoveOverall = rootMoves.first;

    // 2. Iterative Deepening: Đào sâu dần từ depth 1 đến maxDepth trong quỹ thời gian cho phép
    for (int currentDepth = 1; currentDepth <= maxDepth; currentDepth++) {
      try {
        final moveAtDepth = _searchRoot(
          board,
          aiSide,
          rootMoves,
          currentDepth,
          seenPositions,
          bestMoveOverall,
        );
        if (moveAtDepth != null) {
          bestMoveOverall = moveAtDepth;
        }
        // Nếu đã tìm thấy nước chiếu bí chắc chắn thì dừng sớm không cần tính thêm
        if (_stopwatch.elapsedMilliseconds >= maxTimeMs * 0.75) {
          break;
        }
      } on _SearchAbortedException {
        // Hết giờ -> Giữ nguyên kết quả tốt nhất của độ sâu hoàn chỉnh trước đó
        break;
      }
    }

    return bestMoveOverall;
  }

  Move? _searchRoot(
    List<Piece?> board,
    Side aiSide,
    List<Move> rootMoves,
    int depth,
    Set<String> seenPositions,
    Move? previousBestMove,
  ) {
    final nextSide = aiSide == Side.red ? Side.black : Side.red;

    // Lọc bỏ hoàn toàn các nước đi đưa bàn cờ trở lại tình thế cũ (chống phạt trường chiếu)
    final nonRepeatingMoves = <Move>[];
    for (final move in rootMoves) {
      final nextBoard = List<Piece?>.from(board);
      nextBoard[move.to] = nextBoard[move.from];
      nextBoard[move.from] = null;

      final nextKey = _getBoardHash(nextBoard, nextSide);
      if (!seenPositions.contains(nextKey)) {
        nonRepeatingMoves.add(move);
      }
    }

    // Nếu còn nước đi mới không lặp lại hình cờ cũ -> Chỉ xét các nước này
    final candidateMoves = nonRepeatingMoves.isNotEmpty
        ? nonRepeatingMoves
        : rootMoves;

    _sortMoves(board, candidateMoves, previousBestMove);

    Move? bestMove;
    int bestScore = -_inf;
    int alpha = -_inf;
    const int beta = _inf;

    for (final move in candidateMoves) {
      final nextBoard = List<Piece?>.from(board);
      nextBoard[move.to] = nextBoard[move.from];
      nextBoard[move.from] = null;

      final score = -_alphaBeta(nextBoard, depth - 1, -beta, -alpha, nextSide);

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
      if (score > alpha) {
        alpha = score;
      }
    }

    return bestMove;
  }

  int _alphaBeta(
    List<Piece?> board,
    int depth,
    int alpha,
    int beta,
    Side currentSide,
  ) {
    // Kiểm tra hết giờ mỗi 1024 thế cờ duyệt qua
    if ((++_nodesSearched & 1023) == 0) {
      if (_stopwatch.elapsedMilliseconds >= maxTimeMs) {
        throw _SearchAbortedException();
      }
    }

    final originalAlpha = alpha;
    final boardHash = _getBoardHash(board, currentSide);

    // 3. Tra cứu Bảng băm Transposition Table
    final ttEntry = _tt[boardHash];
    if (ttEntry != null && ttEntry.depth >= depth) {
      if (ttEntry.flag == 0) return ttEntry.score;
      if (ttEntry.flag == 1 && ttEntry.score > alpha) alpha = ttEntry.score;
      if (ttEntry.flag == 2 && ttEntry.score < beta) beta = ttEntry.score;
      if (alpha >= beta) return ttEntry.score;
    }

    // Khi chạm đáy độ sâu -> Chuyển sang Quiescence Search để tính nốt các pha ăn quân!
    if (depth <= 0) {
      return _quiescence(board, alpha, beta, currentSide, 4);
    }

    final moves = _generateAllValidMoves(board, currentSide);
    if (moves.isEmpty) {
      return -_mateScore - depth * 100;
    }

    _sortMoves(board, moves, ttEntry?.bestMove);

    int bestScore = -_inf;
    Move? bestMove;
    final nextSide = currentSide == Side.red ? Side.black : Side.red;

    for (final move in moves) {
      final nextBoard = List<Piece?>.from(board);
      nextBoard[move.to] = nextBoard[move.from];
      nextBoard[move.from] = null;

      final score = -_alphaBeta(nextBoard, depth - 1, -beta, -alpha, nextSide);

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
      if (score > alpha) {
        alpha = score;
      }
      if (alpha >= beta) {
        break;
      }
    }

    // Lưu kết quả vào Transposition Table (giới hạn 80,000 mục để tiết kiệm RAM)
    if (_tt.length < 80000) {
      int flag = 0;
      if (bestScore <= originalAlpha) {
        flag = 2;
      } else if (bestScore >= beta) {
        flag = 1;
      }
      _tt[boardHash] = _TTEntry(
        depth: depth,
        score: bestScore,
        flag: flag,
        bestMove: bestMove,
      );
    }

    return bestScore;
  }

  /// 4. Quiescence Search: Chỉ xét tiếp các nước ăn quân để tránh hiệu ứng đường chân trời (Horizon Effect)
  int _quiescence(
    List<Piece?> board,
    int alpha,
    int beta,
    Side currentSide,
    int qDepth,
  ) {
    if ((++_nodesSearched & 1023) == 0) {
      if (_stopwatch.elapsedMilliseconds >= maxTimeMs) {
        throw _SearchAbortedException();
      }
    }

    final standPat = _evaluateBoard(board, currentSide);
    if (qDepth <= 0) return standPat;

    if (standPat >= beta) return beta;
    if (standPat > alpha) alpha = standPat;

    final captureMoves = _generateCaptureMoves(board, currentSide);
    if (captureMoves.isEmpty) return standPat;

    _sortMoves(board, captureMoves, null);
    final nextSide = currentSide == Side.red ? Side.black : Side.red;

    for (final move in captureMoves) {
      final nextBoard = List<Piece?>.from(board);
      nextBoard[move.to] = nextBoard[move.from];
      nextBoard[move.from] = null;

      final score = -_quiescence(
        nextBoard,
        -beta,
        -alpha,
        nextSide,
        qDepth - 1,
      );

      if (score >= beta) return beta;
      if (score > alpha) alpha = score;
    }

    return alpha;
  }

  String _getBoardHash(List<Piece?> board, Side side) {
    final fullFen = FenHelper.boardToFen(board, side);
    final parts = fullFen.split(' ');
    return '${parts[0]} ${parts[1]}';
  }

  /// Sắp xếp nước đi: Nước tốt nhất từ vòng lặp trước -> Ăn quân lớn bằng quân nhỏ -> Nước thường
  void _sortMoves(List<Piece?> board, List<Move> moves, Move? hashMove) {
    int baseVal(PieceType t) => switch (t) {
      PieceType.general => 10000,
      PieceType.chariot => 950,
      PieceType.cannon => 480,
      PieceType.horse => 430,
      PieceType.elephant => 210,
      PieceType.advisor => 210,
      PieceType.soldier => 100,
    };

    moves.sort((a, b) {
      if (hashMove != null) {
        if (a == hashMove) return -1;
        if (b == hashMove) return 1;
      }
      final targetA = board[a.to];
      final targetB = board[b.to];
      final scoreA = targetA != null
          ? (baseVal(targetA.type) * 10 - baseVal(board[a.from]!.type))
          : 0;
      final scoreB = targetB != null
          ? (baseVal(targetB.type) * 10 - baseVal(board[b.from]!.type))
          : 0;
      return scoreB.compareTo(scoreA);
    });
  }

  List<Move> _generateAllValidMoves(List<Piece?> board, Side side) {
    final moves = <Move>[];
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.side == side) {
        final targets = MoveValidator.getValidMoves(board, i);
        for (final to in targets) {
          moves.add(Move(from: i, to: to));
        }
      }
    }
    return moves;
  }

  /// Chỉ lấy các nước đi có ăn quân địch (phục vụ Quiescence Search)
  List<Move> _generateCaptureMoves(List<Piece?> board, Side side) {
    final moves = <Move>[];
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final p = board[i];
      if (p != null && p.side == side) {
        final targets = MoveValidator.getValidMoves(board, i);
        for (final to in targets) {
          if (board[to] != null) {
            moves.add(Move(from: i, to: to));
          }
        }
      }
    }
    return moves;
  }

  int _evaluateBoard(List<Piece?> board, Side perspectiveSide) {
    int totalScore = 0;
    for (int i = 0; i < BoardConstants.totalSquares; i++) {
      final piece = board[i];
      if (piece == null) continue;
      final pieceValue = _getPieceValue(piece, i);
      if (piece.side == perspectiveSide) {
        totalScore += pieceValue;
      } else {
        totalScore -= pieceValue;
      }
    }
    return totalScore;
  }

  int _getPieceValue(Piece piece, int index) {
    final row = index ~/ BoardConstants.cols;
    final col = index % BoardConstants.cols;
    final r = piece.side == Side.red ? row : (9 - row);
    int base = switch (piece.type) {
      PieceType.general => 10000,
      PieceType.chariot => 980,
      PieceType.cannon => 480,
      PieceType.horse => 440,
      PieceType.elephant => 210,
      PieceType.advisor => 210,
      PieceType.soldier => r <= 4 ? 230 : 100,
    };
    int positionalBonus = 0;
    switch (piece.type) {
      case PieceType.cannon:
        if (col == 4) positionalBonus += 40; // Pháo đầu kiểm soát trung lộ
        if (r <= 2) positionalBonus += 30; // Pháo đáy/giác gây áp lực mạnh
        break;
      case PieceType.horse:
        if (col >= 2 && col <= 6 && r <= 7) positionalBonus += 35;
        if (r <= 3 && (col == 2 || col == 6))
          positionalBonus += 45; // Mã ngọa tào
        if (col == 0 || col == 8) positionalBonus -= 25; // Tránh Mã biên
        break;
      case PieceType.chariot:
        if (r == 9 && (col == 0 || col == 8))
          positionalBonus -= 35; // Phạt Xe chưa ra quân
        if (col == 3 || col == 5) positionalBonus += 30; // Xe chiếm lộ sườn
        if (r <= 3) positionalBonus += 40; // Xe tuần hà / kỵ hà
        break;
      case PieceType.soldier:
        if (r <= 4) {
          positionalBonus += (5 - r) * 18;
          if (col >= 3 && col <= 5)
            positionalBonus += 40; // Tốt đầu áp sát cung
        }
        break;
      case PieceType.advisor:
      case PieceType.elephant:
        if (col == 4 && (r == 8 || r == 7))
          positionalBonus += 25; // Sĩ Tượng liên kết
        break;
      case PieceType.general:
        if (r != 9 || col != 4) positionalBonus -= 15;
        break;
    }
    return base + positionalBonus;
  }

  Move? _getOpeningBookMove(String fen) {
    final boardPart = fen.split(' ')[0];
    final turnPart = fen.split(' ')[1];
    final key = '$boardPart $turnPart';
    final random = Random();
    const openingBook = <String, List>{
      // Khai cuộc Đỏ tiên thủ
      'rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/1C5C1/9/RNBAKABNR w': [
        'h2e2',
        'b2e2',
        'g0e2',
        'g3g4',
        'c3c4',
      ],
      // Khai cuộc Đen tiên thủ
      'rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/1C5C1/9/RNBAKABNR b': [
        'h7e7',
        'b7e7',
        'g9e7',
        'g6g5',
      ],
      // Đỏ Pháo đầu phải -> Đen Bình phong mã / Thuận pháo / Nghịch pháo
      'rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/1C2C4/9/RNBAKABNR b': [
        'h9g7',
        'b9c7',
        'h7e7',
        'b7e7',
      ],
      // Đỏ Pháo đầu trái -> Đen đối ứng
      'rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/4C2C1/9/RNBAKABNR b': [
        'b9c7',
        'h9g7',
        'b7e7',
        'h7e7',
      ],
      // Đỏ nhảy Mã phải -> Đen hoàn thiện Bình phong mã
      'rnbakab1r/9/1c4nc1/p1p1p1p1p/9/9/P1P1P1P1P/1C2C1N2/9/RNBAKAB1R b': [
        'b9c7',
        'i9h9',
        'g6g5',
      ],
      // Đỏ nhảy Mã trái -> Đen hoàn thiện Bình phong mã
      'r1bakabnr/9/1cn4c1/p1p1p1p1p/9/9/P1P1P1P1P/2N1C2C1/9/R1BAKABNR b': [
        'h9g7',
        'a9b9',
        'c6c5',
      ],
    };
    final candidates = openingBook[key];
    if (candidates != null && candidates.isNotEmpty) {
      final chosenUcci = candidates[random.nextInt(candidates.length)];
      return FenHelper.ucciToMove(chosenUcci);
    }
    return null;
  }
}
