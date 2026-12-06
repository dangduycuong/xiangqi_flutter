import 'package:image_picker/image_picker.dart';
import 'package:xiangqi_flutter/core/utils/board_scanner_service.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/custom_puzzle_storage.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/board_painter.dart';
import 'package:xiangqi_flutter/presentation/widgets/piece_widget.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

typedef PieceList = List<Piece>;

class BoardEditorScreen extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback? onPlayStarted;

  const BoardEditorScreen({
    super.key,
    required this.language,
    this.onPlayStarted,
  });

  @override
  State<BoardEditorScreen> createState() => _BoardEditorScreenState();
}

class _BoardEditorScreenState extends State<BoardEditorScreen> {
  late BoardGrid _board;
  Piece? _selectedBrush;
  Side _firstTurn = Side.red;
  int? _maxMoves; // null = không giới hạn số nước
  final BoardScannerService _scannerService = BoardScannerService();
  bool _isScanning = false;

  @override
  void dispose() {
    _scannerService.dispose();
    super.dispose();
  }

  Future<void> _handleScanBoard() async {
    if (_isScanning) return;
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: WoodenColors.panelCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: WoodenColors.textDarkBrown,
              ),
              title: const Text(
                'Chụp ảnh bàn cờ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: WoodenColors.textDarkBrown,
              ),
              title: const Text(
                'Chọn từ thư viện ảnh',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    setState(() => _isScanning = true);
    try {
      final String? fenResult = await _scannerService.scanBoardFromImage(
        source,
      );
      if (!mounted) return;

      if (fenResult != null) {
        final newBoard = FenHelper.fenToBoard(fenResult);
        setState(() {
          _board = newBoard;
          _isScanning = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã nhận diện thế cờ từ ảnh!')),
        );
      } else {
        setState(() => _isScanning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không nhận diện được quân cờ nào trong ảnh.'),
          ),
        );
      }
    } catch (e, stack) {
      if (!mounted) return;
      setState(() => _isScanning = false);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chi tiết lỗi'),
          content: SingleChildScrollView(child: SelectableText('$e\n\n$stack')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted && _isScanning) {
        setState(() => _isScanning = false);
      }
    }
  }

  static const PieceList _redPalette = [
    Piece(side: Side.red, type: PieceType.general),
    Piece(side: Side.red, type: PieceType.advisor),
    Piece(side: Side.red, type: PieceType.elephant),
    Piece(side: Side.red, type: PieceType.horse),
    Piece(side: Side.red, type: PieceType.chariot),
    Piece(side: Side.red, type: PieceType.cannon),
    Piece(side: Side.red, type: PieceType.soldier),
  ];

  static const PieceList _blackPalette = [
    Piece(side: Side.black, type: PieceType.general),
    Piece(side: Side.black, type: PieceType.advisor),
    Piece(side: Side.black, type: PieceType.elephant),
    Piece(side: Side.black, type: PieceType.horse),
    Piece(side: Side.black, type: PieceType.chariot),
    Piece(side: Side.black, type: PieceType.cannon),
    Piece(side: Side.black, type: PieceType.soldier),
  ];

  @override
  void initState() {
    super.initState();
    _clearToOnlyGenerals();
  }

  void _clearToOnlyGenerals() {
    setState(() {
      _board = List.filled(BoardConstants.totalSquares, null);
      _board[4] = const Piece(side: Side.black, type: PieceType.general);
      _board[85] = const Piece(side: Side.red, type: PieceType.general);
    });
  }

  void _resetFullBoard() {
    setState(() {
      _board = FenHelper.fenToBoard(BoardConstants.initialFenRedFirst);
    });
  }

  String _getValidationErrorText(BoardValidationError error, AppStrings s) {
    if (error == BoardValidationError.missingGenerals) {
      return s.missingGeneralsError;
    }
    return switch ((widget.language, error)) {
      (AppLanguage.vi, BoardValidationError.invalidPieceCount) =>
        'Số lượng quân cờ vượt quá quy định!',
      (AppLanguage.vi, BoardValidationError.invalidPiecePosition) =>
        'Vị trí Tướng, Sĩ, Tượng hoặc Tốt sai luật cờ tướng!',
      (AppLanguage.vi, BoardValidationError.facingGenerals) =>
        'Hai Tướng không được đối mặt trực tiếp!',
      (AppLanguage.vi, BoardValidationError.opponentInCheck) =>
        'Thế cờ không hợp lệ: Đối phương đang bị chiếu tướng!',
      (AppLanguage.vi, _) => 'Bên đi trước đã hết nước đi hợp lệ!',

      (AppLanguage.en, BoardValidationError.invalidPieceCount) =>
        'Too many pieces of the same type!',
      (AppLanguage.en, BoardValidationError.invalidPiecePosition) =>
        'Invalid position for General, Advisor, Elephant, or Soldier!',
      (AppLanguage.en, BoardValidationError.facingGenerals) =>
        'Generals cannot face each other directly!',
      (AppLanguage.en, BoardValidationError.opponentInCheck) =>
        'Invalid board: Opponent General is already in check!',
      (AppLanguage.en, _) => 'The side to move has no legal moves left!',

      (AppLanguage.zhHans, BoardValidationError.invalidPieceCount) =>
        '棋子数量超过规则限制！',
      (AppLanguage.zhHans, BoardValidationError.invalidPiecePosition) =>
        '帅/将、仕/士、相/象或兵/卒位置不合法！',
      (AppLanguage.zhHans, BoardValidationError.facingGenerals) => '将帅不能直接对面！',
      (AppLanguage.zhHans, BoardValidationError.opponentInCheck) =>
        '非法局面：非行棋方正被将军！',
      (AppLanguage.zhHans, _) => '先走方已无合法着法！',

      (AppLanguage.zhHant, BoardValidationError.invalidPieceCount) =>
        '棋子數量超過規則限制！',
      (AppLanguage.zhHant, BoardValidationError.invalidPiecePosition) =>
        '帥/將、仕/士、相/象或兵/卒位置不合法！',
      (AppLanguage.zhHant, BoardValidationError.facingGenerals) => '將帥不能直接對面！',
      (AppLanguage.zhHant, BoardValidationError.opponentInCheck) =>
        '非法局面：非行棋方正被將軍！',
      (AppLanguage.zhHant, _) => '先走方已無合法著法！',

      (AppLanguage.ja, BoardValidationError.invalidPieceCount) =>
        '駒の数が規定を超えています！',
      (AppLanguage.ja, BoardValidationError.invalidPiecePosition) =>
        '将・士・象・兵の配置がルール違反です！',
      (AppLanguage.ja, BoardValidationError.facingGenerals) =>
        '将と帥が直接向き合うことはできません！',
      (AppLanguage.ja, BoardValidationError.opponentInCheck) =>
        '不正な盤面：相手がすでに王手されています！',
      (AppLanguage.ja, _) => '手番側に合法手がありません！',

      (AppLanguage.ko, BoardValidationError.invalidPieceCount) =>
        '기물 수가 규칙을 초과했습니다!',
      (AppLanguage.ko, BoardValidationError.invalidPiecePosition) =>
        '장/수, 사, 상, 졸/병의 위치가 규칙에 어긋납니다!',
      (AppLanguage.ko, BoardValidationError.facingGenerals) =>
        '장과 수가 직접 마주볼 수 없습니다!',
      (AppLanguage.ko, BoardValidationError.opponentInCheck) =>
        '잘못된 배치: 상대 왕이 이미 장군 상태입니다!',
      (AppLanguage.ko, _) => '선공 측에 둘 수 있는 합법적인 수가 없습니다!',
    };
  }

  void _onSquareTap(int index) {
    SoundHelper.playMove();
    setState(() {
      if (_selectedBrush == null) {
        _board[index] = null;
      } else {
        final existing = _board[index];
        if (existing != null &&
            existing.side == _selectedBrush!.side &&
            existing.type == _selectedBrush!.type) {
          _board[index] = null;
          return;
        }

        if (_selectedBrush!.type == PieceType.general) {
          for (int i = 0; i < 90; i++) {
            if (_board[i]?.type == PieceType.general &&
                _board[i]?.side == _selectedBrush!.side) {
              _board[i] = null;
            }
          }
        }

        _board[index] = _selectedBrush;
      }
    });
  }

  void _playImmediately(AppStrings s) {
    final validationError = FenHelper.validateBoard(_board, _firstTurn);
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_getValidationErrorText(validationError, s)),
          backgroundColor: Colors.red.shade900,
        ),
      );
      return;
    }

    final fen = FenHelper.boardToFen(_board, _firstTurn);
    final customPuzzle = XiangqiPuzzle(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      difficulty: PuzzleDifficulty.hard,
      fen: fen,
      isCustom: true,
      maxMoves: _maxMoves,
      titles: {
        AppLanguage.vi: s.customBoardEditor,
        AppLanguage.en: s.customBoardEditor,
        AppLanguage.zhHans: s.customBoardEditor,
        AppLanguage.zhHant: s.customBoardEditor,
        AppLanguage.ja: s.customBoardEditor,
        AppLanguage.ko: s.customBoardEditor,
      },
      hints: const {},
    );

    context.read<GameBloc>().add(PuzzleStarted(customPuzzle));
    Navigator.pop(context);
    widget.onPlayStarted?.call();
  }

  Future<void> _showSaveDialog(AppStrings s) async {
    final validationError = FenHelper.validateBoard(_board, _firstTurn);
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_getValidationErrorText(validationError, s)),
          backgroundColor: Colors.red.shade900,
        ),
      );
      return;
    }

    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                decoration: BoxDecoration(
                  color: WoodenColors.panelCream,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: WoodenColors.woodMid, width: 5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.savePuzzle,
                      style: const TextStyle(
                        color: WoodenColors.textDarkBrown,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      style: const TextStyle(
                        color: WoodenColors.textDarkBrown,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFE7D0A9),
                        hintText: s.puzzleNameHint,
                        hintStyle: TextStyle(
                          color: WoodenColors.textDarkBrown.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: WoodenColors.woodMid,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () async {
                        final fen = FenHelper.boardToFen(_board, _firstTurn);
                        await CustomPuzzleStorage.savePuzzle(
                          title: controller.text,
                          fen: fen,
                          maxMoves: _maxMoves,
                        );
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx, true);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [
                              WoodenColors.woodLight,
                              WoodenColors.woodMid,
                            ],
                          ),
                          border: Border.all(
                            color: WoodenColors.woodDark,
                            width: 1.8,
                          ),
                        ),
                        child: Text(
                          s.savePuzzle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: WoodenColors.textDarkBrown,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -12,
                right: -10,
                child: WoodenCircleButton(
                  icon: Icons.close_rounded,
                  size: 38,
                  onPressed: () => Navigator.pop(dialogCtx, false),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ ${s.savePuzzle}'),
          backgroundColor: Colors.green.shade800,
        ),
      );
    }
  }

  Widget _buildTurnButton({
    required String label,
    required Side side,
    required Color badgeColor,
  }) {
    final selected = _firstTurn == side;
    return GestureDetector(
      onTap: () => setState(() => _firstTurn = side),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: selected
              ? const LinearGradient(
                  colors: [WoodenColors.woodLight, WoodenColors.woodMid],
                )
              : null,
          color: selected ? null : Colors.black38,
          border: Border.all(
            color: selected
                ? Colors.amberAccent
                : WoodenColors.goldBorder.withValues(alpha: 0.4),
            width: selected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 16,
              color: selected ? badgeColor : Colors.white54,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? WoodenColors.textDarkBrown
                    : const Color(0xFFFFECB3),
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.1,
            colors: [WoodenColors.bgLight, WoodenColors.bgDark],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    WoodenCircleButton(
                      icon: Icons.reply_rounded,
                      size: 42,
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.customBoardEditor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFECB3),
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'serif',
                        ),
                      ),
                    ),
                    // --- DÁN NÚT QUÉT ẢNH VÀO ĐÂY ---
                    if (_isScanning)
                      const SizedBox(
                        key: ValueKey('scanning_loader'),
                        width: 42,
                        height: 42,
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Color(0xFFFFECB3),
                          ),
                        ),
                      )
                    else
                      WoodenCircleButton(
                        key: const ValueKey('scan_button'),
                        icon: Icons.document_scanner_rounded,
                        tooltip: 'Quét từ ảnh',
                        size: 42,
                        onPressed: _handleScanBoard,
                      ),
                    const SizedBox(width: 8),
                    // --- HẾT PHẦN DÁN ---

                    WoodenCircleButton(
                      icon: Icons.delete_sweep_rounded,
                      tooltip: s.clearBoard,
                      size: 42,
                      onPressed: _clearToOnlyGenerals,
                    ),
                    const SizedBox(width: 8),
                    WoodenCircleButton(
                      icon: Icons.grid_on_rounded,
                      tooltip: s.resetBoard,
                      size: 42,
                      onPressed: _resetFullBoard,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildTurnButton(
                      label: s.redSide,
                      side: Side.red,
                      badgeColor: const Color(0xFFB71C1C),
                    ),
                    _buildTurnButton(
                      label: s.blackSide,
                      side: Side.black,
                      badgeColor: const Color(0xFF1E1E1E),
                    ),
                    _buildMoveLimitSelector(),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5D3A1A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: WoodenColors.goldBorder,
                          width: 2.2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 14,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: AspectRatio(
                        aspectRatio: 9 / 10,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final pieceSize = (constraints.maxWidth / 9) * 0.88;
                            return Stack(
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(painter: BoardPainter()),
                                ),
                                GridView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: BoardConstants.cols,
                                      ),
                                  itemCount: BoardConstants.totalSquares,
                                  itemBuilder: (context, index) {
                                    final piece = _board[index];
                                    return GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => _onSquareTap(index),
                                      child: Center(
                                        child: piece != null
                                            ? PieceWidget(
                                                piece: piece,
                                                isSelected: false,
                                                size: pieceSize,
                                              )
                                            : Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.brown
                                                      .withValues(alpha: 0.25),
                                                ),
                                              ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                decoration: BoxDecoration(
                  color: WoodenColors.panelCream,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: WoodenColors.woodMid, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildPaletteRow(_redPalette),
                    const SizedBox(height: 6),
                    _buildPaletteRow(_blackPalette, includeEraser: true),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildWoodenActionBtn(
                          icon: Icons.bookmark_add_rounded,
                          label: s.savePuzzle,
                          colors: const [
                            WoodenColors.woodLight,
                            WoodenColors.woodMid,
                          ],
                          textColor: WoodenColors.textDarkBrown,
                          onTap: () => _showSaveDialog(s),
                        ),
                        _buildWoodenActionBtn(
                          icon: Icons.play_arrow_rounded,
                          label: s.playNow,
                          colors: const [Color(0xFFB71C1C), Color(0xFF7F0000)],
                          textColor: const Color(0xFFFFECB3),
                          onTap: () => _playImmediately(s),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoveLimitSelector() {
    final limitLabel = switch (widget.language) {
      AppLanguage.vi => _maxMoves == null ? 'Nước: ∞' : 'Tối đa: $_maxMoves',
      AppLanguage.en => _maxMoves == null ? 'Moves: ∞' : 'Max: $_maxMoves',
      AppLanguage.zhHans => _maxMoves == null ? '步数: ∞' : '限 $_maxMoves 步',
      AppLanguage.zhHant => _maxMoves == null ? '步數: ∞' : '限 $_maxMoves 步',
      AppLanguage.ja => _maxMoves == null ? '手数: ∞' : '$_maxMoves 手以内',
      AppLanguage.ko => _maxMoves == null ? '수 제한: ∞' : '$_maxMoves수 이내',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: _maxMoves != null ? const Color(0xFF5D3A1A) : Colors.black38,
        border: Border.all(
          color: _maxMoves != null
              ? Colors.amberAccent
              : WoodenColors.goldBorder.withValues(alpha: 0.4),
          width: _maxMoves != null ? 1.8 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_maxMoves != null)
            GestureDetector(
              onTap: () => setState(() {
                if (_maxMoves! <= 1) {
                  _maxMoves = null;
                } else {
                  _maxMoves = _maxMoves! - 1;
                }
              }),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.remove_circle_outline_rounded,
                  size: 18,
                  color: Color(0xFFFFECB3),
                ),
              ),
            ),
          GestureDetector(
            onTap: () => setState(() {
              _maxMoves = _maxMoves == null ? 5 : null;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                limitLabel,
                style: const TextStyle(
                  color: Color(0xFFFFECB3),
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() {
              _maxMoves = (_maxMoves ?? 0) + 1;
            }),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                Icons.add_circle_outline_rounded,
                size: 18,
                color: Color(0xFFFFECB3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWoodenActionBtn({
    required IconData icon,
    required String label,
    required List<Color> colors,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          border: Border.all(color: WoodenColors.woodDark, width: 1.8),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              offset: Offset(0, 3),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: textColor, size: 19),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaletteRow(PieceList pieces, {bool includeEraser = false}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ...pieces.map((p) {
            final isSelected =
                _selectedBrush != null &&
                _selectedBrush!.side == p.side &&
                _selectedBrush!.type == p.type;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => setState(() => _selectedBrush = p),
                child: PieceWidget(piece: p, isSelected: isSelected, size: 38),
              ),
            );
          }),
          if (includeEraser)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: GestureDetector(
                onTap: () => setState(() => _selectedBrush = null),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _selectedBrush == null
                        ? const Color(0xFFB71C1C)
                        : WoodenColors.woodDark.withValues(alpha: 0.25),
                    border: Border.all(
                      color: _selectedBrush == null
                          ? Colors.amberAccent
                          : WoodenColors.woodDark,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.cleaning_services_rounded,
                    color: _selectedBrush == null
                        ? Colors.white
                        : WoodenColors.textDarkBrown,
                    size: 18,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
