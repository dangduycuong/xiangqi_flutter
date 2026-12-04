import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

class NewGameDialog extends StatefulWidget {
  final GameState currentState;

  const NewGameDialog({super.key, required this.currentState});

  static Future<void> show(BuildContext context, GameState currentState) {
    final bloc = context.read<GameBloc>();
    return showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: NewGameDialog(currentState: currentState),
      ),
    );
  }

  @override
  State<NewGameDialog> createState() => _NewGameDialogState();
}

class _NewGameDialogState extends State<NewGameDialog> {
  late GameMode _selectedMode;
  late Side _selectedSide;
  late bool _isPlayerFirst;
  late TimeLimit _selectedTimeLimit;

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.currentState.gameMode;
    _selectedSide = widget.currentState.playerSide;
    _isPlayerFirst = widget.currentState.isPlayerFirst;
    _selectedTimeLimit = widget.currentState.timeLimit;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF3E2716),
      title: Text(
        'Thiết lập ván mới',
        style: TextStyle(color: Colors.amber.shade100),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '1. Chế độ chơi:',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Đấu với Máy'),
                  selected: _selectedMode == GameMode.vsAi,
                  onSelected: (_) =>
                      setState(() => _selectedMode = GameMode.vsAi),
                ),
                ChoiceChip(
                  label: const Text('2 Người chơi'),
                  selected: _selectedMode == GameMode.twoPlayers,
                  onSelected: (_) =>
                      setState(() => _selectedMode = GameMode.twoPlayers),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_selectedMode == GameMode.vsAi) ...[
              const Text(
                '2. Bạn cầm quân màu gì?',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Quân Đỏ'),
                    selected: _selectedSide == Side.red,
                    onSelected: (_) => setState(() => _selectedSide = Side.red),
                  ),
                  ChoiceChip(
                    label: const Text('Quân Đen'),
                    selected: _selectedSide == Side.black,
                    onSelected: (_) =>
                        setState(() => _selectedSide = Side.black),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                '3. Thỏa thuận ai đi trước?',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Bạn đi trước'),
                    selected: _isPlayerFirst,
                    onSelected: (_) => setState(() => _isPlayerFirst = true),
                  ),
                  ChoiceChip(
                    label: const Text('Máy đi trước'),
                    selected: !_isPlayerFirst,
                    onSelected: (_) => setState(() => _isPlayerFirst = false),
                  ),
                ],
              ),
            ] else ...[
              const Text(
                '2. Phe đi trước:',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Đỏ đi trước'),
                    selected: _selectedSide == Side.red,
                    onSelected: (_) => setState(() {
                      _selectedSide = Side.red;
                      _isPlayerFirst = true;
                    }),
                  ),
                  ChoiceChip(
                    label: const Text('Đen đi trước'),
                    selected: _selectedSide == Side.black,
                    onSelected: (_) => setState(() {
                      _selectedSide = Side.black;
                      _isPlayerFirst = true;
                    }),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Thời gian mỗi bên (tùy chọn):',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TimeLimit.values
                  .map(
                    (limit) => ChoiceChip(
                      label: Text(limit.label),
                      selected: _selectedTimeLimit == limit,
                      onSelected: (_) =>
                          setState(() => _selectedTimeLimit = limit),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy', style: TextStyle(color: Colors.white54)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber.shade700,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
            context.read<GameBloc>().add(
              GameStarted(
                gameMode: _selectedMode,
                playerSide: _selectedSide,
                isPlayerFirst: _selectedMode == GameMode.twoPlayers
                    ? true
                    : _isPlayerFirst,
                timeLimit: _selectedTimeLimit,
              ),
            );
          },
          child: const Text('Bắt đầu'),
        ),
      ],
    );
  }
}
