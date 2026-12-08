import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:xiangqi_flutter/core/constants/board_constants.dart';
import 'package:xiangqi_flutter/core/constants/puzzle_constants.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/board_scanner_service.dart';
import 'package:xiangqi_flutter/core/utils/fen_helper.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/board_editor_validator.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/widgets/editor_chess_board.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/widgets/editor_piece_palette.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/widgets/editor_top_bar.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/widgets/editor_turn_controls.dart';
import 'package:xiangqi_flutter/presentation/screens/board_editor/widgets/save_puzzle_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class BoardEditorScreen extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback? onPlayStarted;
  final bool autoOpenScanner;

  const BoardEditorScreen({
    super.key,
    required this.language,
    this.onPlayStarted,
    this.autoOpenScanner = false,
  });

  @override
  State<BoardEditorScreen> createState() => _BoardEditorScreenState();
}

class _BoardEditorScreenState extends State<BoardEditorScreen> {
  late BoardGrid _board;
  Piece? _selectedBrush;
  Side _firstTurn = Side.red;
  int? _maxMoves;
  final BoardScannerService _scannerService = BoardScannerService();
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _clearToOnlyGenerals();
    if (widget.autoOpenScanner) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handleScanBoard();
      });
    }
  }

  @override
  void dispose() {
    _scannerService.dispose();
    super.dispose();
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

  Map<String, String> get _scannerTexts {
    switch (widget.language) {
      case AppLanguage.vi:
        return {
          'camera': 'Chụp ảnh bàn cờ',
          'gallery': 'Chọn từ thư viện ảnh',
          'success': 'Đã nhận diện thế cờ từ ảnh!',
          'empty': 'Không nhận diện được quân cờ nào trong ảnh.',
          'error': 'Máy chủ AI đang bận hoặc mất kết nối, vui lòng thử lại.',
        };
      case AppLanguage.zhHans:
        return {
          'camera': '拍摄棋盘照片',
          'gallery': '从相册选择',
          'success': '已成功识别棋局！',
          'empty': '未在图片中识别到棋子。',
          'error': 'AI 服务繁忙或网络异常，请重试。',
        };
      case AppLanguage.zhHant:
        return {
          'camera': '拍攝棋盤照片',
          'gallery': '從相簿選擇',
          'success': '已成功識別棋局！',
          'empty': '未在圖片中識別到棋子。',
          'error': 'AI 服務繁忙或網路異常，請重試。',
        };
      case AppLanguage.ja:
        return {
          'camera': '盤面を撮影',
          'gallery': 'ライブラリから選択',
          'success': '盤面を認識しました！',
          'empty': '画像から駒を認識できませんでした。',
          'error': 'AIサーバーが混雑しているかオフラインです。再試行してください。',
        };
      case AppLanguage.ko:
        return {
          'camera': '체스판 사진 촬영',
          'gallery': '앨범에서 선택',
          'success': '기보를 인식했습니다!',
          'empty': '이미지에서 기물을 인식하지 못했습니다.',
          'error': 'AI 서버가 혼잡하거나 오프라인 상태입니다. 다시 시도해 주세요.',
        };
      case AppLanguage.en:
        return {
          'camera': 'Take Photo of Board',
          'gallery': 'Choose from Photo Library',
          'success': 'Board position recognized!',
          'empty': 'No chess pieces detected in the image.',
          'error': 'AI service is busy or offline. Please try again.',
        };
    }
  }

  Future<void> _handleScanBoard() async {
    if (_isScanning) return;
    final t = _scannerTexts;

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
              title: Text(
                t['camera']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: WoodenColors.textDarkBrown,
              ),
              title: Text(
                t['gallery']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t['success']!)));
      } else {
        setState(() => _isScanning = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t['empty']!)));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isScanning = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t['error']!)));
    } finally {
      if (mounted && _isScanning) {
        setState(() => _isScanning = false);
      }
    }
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
          for (int i = 0; i < BoardConstants.totalSquares; i++) {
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
          content: Text(
            BoardEditorValidator.getErrorText(
              validationError,
              widget.language,
              s,
            ),
          ),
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
          content: Text(
            BoardEditorValidator.getErrorText(
              validationError,
              widget.language,
              s,
            ),
          ),
          backgroundColor: Colors.red.shade900,
        ),
      );
      return;
    }

    final fen = FenHelper.boardToFen(_board, _firstTurn);
    final saved = await SavePuzzleDialog.show(
      context,
      strings: s,
      fen: fen,
      maxMoves: _maxMoves,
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
              EditorTopBar(
                strings: s,
                isScanning: _isScanning,
                onBack: () => Navigator.pop(context),
                onScanBoard: _handleScanBoard,
                onClearBoard: _clearToOnlyGenerals,
                onResetBoard: _resetFullBoard,
              ),
              EditorTurnControls(
                language: widget.language,
                strings: s,
                firstTurn: _firstTurn,
                maxMoves: _maxMoves,
                onTurnChanged: (side) => setState(() => _firstTurn = side),
                onMaxMovesChanged: (moves) => setState(() => _maxMoves = moves),
              ),
              EditorChessBoard(board: _board, onSquareTap: _onSquareTap),
              EditorPiecePalette(
                strings: s,
                selectedBrush: _selectedBrush,
                onBrushSelected: (piece) =>
                    setState(() => _selectedBrush = piece),
                onSaveTap: () => _showSaveDialog(s),
                onPlayTap: () => _playImmediately(s),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
