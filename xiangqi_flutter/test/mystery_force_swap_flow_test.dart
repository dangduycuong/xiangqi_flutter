import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiangqi_flutter/domain/entities/move.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/domain/rules/move_validator.dart';
import 'package:xiangqi_flutter/engine/xiangqi_engine.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

class _FakeXiangqiEngine implements XiangqiEngine {
  @override
  Future<Move?> getBestMove(
    String fen,
    AiDifficulty difficulty, {
    List<String> fenHistory = const [],
  }) async => null;

  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    const audioChannel = MethodChannel('xyz.luan/audioplayers');
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(pathChannel, (_) async => '/tmp');
    const globalAudioChannel = MethodChannel('xyz.luan/audioplayers.global');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(globalAudioChannel, (_) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(audioChannel, (_) async => null);
  });

  test('Chuỗi Ép nước -> Đi thay -> Đổi quân -> Hủy ép hoạt động trơn tru', () async {
    final bloc = GameBloc(engine: _FakeXiangqiEngine());

    bloc.add(
      const GameStarted(
        gameMode: GameMode.vsAi,
        playerSide: Side.red,
        isMysteryMode: true,
        isPlayerFirst: true,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // 1. Người chơi (Đỏ) đi nước đầu tiên (Chốt cột 0 tiến 1: index 54 -> 45)
    bloc.add(const SquareTapped(54));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(const SquareTapped(45));
    await Future<void>.delayed(const Duration(milliseconds: 200));

    // Sau lượt Đỏ, AI (Đen) đã tự đánh 1 nước, lượt quay về Đỏ và fenHistory >= 3
    expect(bloc.state.currentTurn, Side.red);
    expect(bloc.state.fenHistory.length, greaterThanOrEqualTo(3));

    // 2. Bấm Ép nước: hoàn tác nước AI, bật isForcingAiMove = true, lượt về Đen
    bloc.add(const ForceAiMoveToggled());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.isForcingAiMove, isTrue);
    expect(bloc.state.currentTurn, Side.black);

    // 3. Người dùng đi thay Đen (Chốt Đen cột 0 tiến 1: index 27 -> 36)
    bloc.add(const SquareTapped(27));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    bloc.add(const SquareTapped(36));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // Chế độ Ép nước VẪN GIỮ NGUYÊN để người dùng kịp đổi quân, lượt về Đỏ
    expect(bloc.state.isForcingAiMove, isTrue);
    expect(bloc.state.currentTurn, Side.red);
    expect(bloc.state.board[36]?.isFaceDown, isFalse);

    // 4. Người dùng bấm Đổi quân vừa lật ở index 36 thành Xe (chariot)
    bloc.add(
      const RevealedPieceChanged(index: 36, newType: PieceType.chariot),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.board[36]?.type, PieceType.chariot);
    expect(bloc.state.isForcingAiMove, isTrue);
    expect(bloc.state.fenHistory.length, greaterThanOrEqualTo(3));

    // 5. Bấm Hủy ép: tắt isForcingAiMove, bàn cờ giữ nguyên Xe mới đổi
    bloc.add(const ForceAiMoveToggled());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.isForcingAiMove, isFalse);
    expect(bloc.state.board[36]?.type, PieceType.chariot);

    await bloc.close();
  });

  test('Đổi quân tạo thế chiếu bí xác định đúng phe thắng (MoveValidator.isCheckmate)', () {
    final board = List<Piece?>.filled(90, null);
    board[4] = const Piece(side: Side.black, type: PieceType.general);
    board[85] = const Piece(side: Side.red, type: PieceType.general);
    // Hai Xe Đỏ khóa chặt cột 3 và cột 5, Xe Đỏ ở hàng 1 cột 4 chiếu bí Tướng Đen
    board[3] = const Piece(side: Side.red, type: PieceType.chariot);
    board[5] = const Piece(side: Side.red, type: PieceType.chariot);
    board[13] = const Piece(side: Side.red, type: PieceType.chariot);

    expect(MoveValidator.isCheckmate(board, Side.black), isTrue);
    expect(MoveValidator.isCheckmate(board, Side.red), isFalse);
  });
}
