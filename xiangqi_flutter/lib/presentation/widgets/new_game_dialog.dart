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
  late Side _selectedSide;
  late bool _isPlayerFirst;

  @override
  void initState() {
    super.initState();
    _selectedSide = widget.currentState.playerSide;
    _isPlayerFirst = widget.currentState.isPlayerFirst;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF3E2716),
      title: Text(
        'Thiết lập ván mới',
        style: TextStyle(color: Colors.amber.shade100),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '1. Bạn cầm quân màu gì?',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Quân Đỏ'),
                selected: _selectedSide == Side.red,
                onSelected: (_) => setState(() => _selectedSide = Side.red),
              ),
              const SizedBox(width: 12),
              ChoiceChip(
                label: const Text('Quân Đen'),
                selected: _selectedSide == Side.black,
                onSelected: (_) => setState(() => _selectedSide = Side.black),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '2. Thỏa thuận ai đi trước?',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Bạn đi trước'),
                selected: _isPlayerFirst,
                onSelected: (_) => setState(() => _isPlayerFirst = true),
              ),
              const SizedBox(width: 12),
              ChoiceChip(
                label: const Text('Máy đi trước'),
                selected: !_isPlayerFirst,
                onSelected: (_) => setState(() => _isPlayerFirst = false),
              ),
            ],
          ),
        ],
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
                playerSide: _selectedSide,
                isPlayerFirst: _isPlayerFirst,
              ),
            );
          },
          child: const Text('Bắt đầu'),
        ),
      ],
    );
  }
}
