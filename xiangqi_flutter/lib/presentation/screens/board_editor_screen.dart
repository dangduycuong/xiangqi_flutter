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

typedef PieceList = List<Piece>;

class BoardEditorScreen extends StatefulWidget {
  final AppLanguage language;

  const BoardEditorScreen({super.key, required this.language});

  @override
  State<BoardEditorScreen> createState() => _BoardEditorScreenState();
}

class _BoardEditorScreenState extends State<BoardEditorScreen> {
  late BoardGrid _board;
  Piece? _selectedBrush; // Quân đang chọn ở khay dưới để chấm lên bàn cờ (null = cục tẩy xóa quân)
  Side _firstTurn = Side.red;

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

  /// Đặt sẵn 2 Tướng ở vị trí chuẩn để người chơi tiện xếp các quân xung quanh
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

  bool _isBoardValid() {
    bool hasRedGeneral = false;
    bool hasBlackGeneral = false;
    for (final p in _board) {
      if (p?.type == PieceType.general) {
        if (p!.side == Side.red) hasRedGeneral = true;
        if (p.side == Side.black) hasBlackGeneral = true;
      }
    }
    return hasRedGeneral && hasBlackGeneral;
  }

  void _onSquareTap(int index) {
    SoundHelper.playMove();
    setState(() {
      if (_selectedBrush == null) {
        // Đang chọn Cục tẩy -> Xóa quân tại ô này
        _board[index] = null;
      } else {
        // Nếu bấm lại đúng quân giống hệt đang nằm ở ô này -> Xóa quân cho tiện
        final existing = _board[index];
        if (existing != null &&
            existing.side == _selectedBrush!.side &&
            existing.type == _selectedBrush!.type) {
          _board[index] = null;
          return;
        }

        // Nếu đang đặt Tướng -> Tự động xóa Tướng cũ cùng màu (mỗi bên chỉ có 1 Tướng)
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
    if (!_isBoardValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.missingGeneralsError),
          backgroundColor: Colors.red.shade800,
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
      titles: {
        AppLanguage.vi: s.customBoardEditor,
        AppLanguage.en: s.customBoardEditor,
        AppLanguage.zhHans: s.customBoardEditor,
        AppLanguage.zhHant: s.customBoardEditor,
      },
      hints: const {},
    );

    context.read<GameBloc>().add(PuzzleStarted(customPuzzle));
    Navigator.pop(context);
  }

  Future<void> _showSaveDialog(AppStrings s) async {
    if (!_isBoardValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.missingGeneralsError),
          backgroundColor: Colors.red.shade800,
        ),
      );
      return;
    }

    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF3E2716),
        title: Text(
          s.savePuzzle,
          style: const TextStyle(color: Color(0xFFFFECB3)),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: s.puzzleNameHint,
            hintStyle: const TextStyle(color: Colors.white38),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFFFCA28)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(
              s.cancel,
              style: const TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final fen = FenHelper.boardToFen(_board, _firstTurn);
              await CustomPuzzleStorage.savePuzzle(
                title: controller.text,
                fen: fen,
              );
              if (dialogCtx.mounted) Navigator.pop(dialogCtx, true);
            },
            child: Text(s.savePuzzle),
          ),
        ],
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

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);

    return Scaffold(
      backgroundColor: const Color(0xFF1F1209),
      appBar: AppBar(
        title: Text(s.customBoardEditor),
        backgroundColor: const Color(0xFF3E2716),
        foregroundColor: const Color(0xFFFFECB3),
        actions: [
          TextButton.icon(
            onPressed: _clearToOnlyGenerals,
            icon: const Icon(
              Icons.delete_sweep_rounded,
              color: Colors.amberAccent,
              size: 20,
            ),
            label: Text(
              s.clearBoard,
              style: const TextStyle(color: Colors.amberAccent, fontSize: 12),
            ),
          ),
          TextButton.icon(
            onPressed: _resetFullBoard,
            icon: const Icon(
              Icons.grid_on_rounded,
              color: Colors.white70,
              size: 18,
            ),
            label: Text(
              s.resetBoard,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Chọn phe đi trước
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: Text(
                      s.redSide,
                      style: TextStyle(
                        color: _firstTurn == Side.red
                            ? Colors.white
                            : Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: _firstTurn == Side.red,
                    selectedColor: const Color(0xFFC62828),
                    backgroundColor: const Color(0xFF2C1E12),
                    checkmarkColor: Colors.white,
                    onSelected: (_) => setState(() => _firstTurn = Side.red),
                  ),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: Text(
                      s.blackSide,
                      style: TextStyle(
                        color: _firstTurn == Side.black
                            ? Colors.white
                            : Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: _firstTurn == Side.black,
                    selectedColor: Colors.grey.shade800,
                    backgroundColor: const Color(0xFF2C1E12),
                    checkmarkColor: Colors.white,
                    onSelected: (_) => setState(() => _firstTurn = Side.black),
                  ),
                ],
              ),
            ),

            // Bàn cờ xếp quân
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
                                              color: Colors.brown.withValues(
                                                alpha: 0.25,
                                              ),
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
            // Khay chọn quân cờ Đỏ / Đen & Cục tẩy
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              color: const Color(0xFF2C1E12),
              child: Column(
                children: [
                  _buildPaletteRow(_redPalette),
                  const SizedBox(height: 6),
                  _buildPaletteRow(_blackPalette, includeEraser: true),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _showSaveDialog(s),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5D4037),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.bookmark_add_rounded, size: 18),
                        label: Text(s.savePuzzle),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _playImmediately(s),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: Text(
                          s.playNow,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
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
                        ? Colors.redAccent
                        : Colors.white12,
                    border: Border.all(
                      color: _selectedBrush == null
                          ? Colors.amberAccent
                          : Colors.white24,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.cleaning_services_rounded,
                    color: Colors.white,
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
