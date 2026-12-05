import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';

typedef BoolCallback = ValueChanged<bool>;

class NewGameDialog extends StatefulWidget {
  final GameState currentState;
  final VoidCallback? onStarted;

  const NewGameDialog({super.key, required this.currentState, this.onStarted});

  static Future<void> show(
    BuildContext context,
    GameState currentState, {
    VoidCallback? onStarted,
  }) {
    final bloc = context.read<GameBloc>();
    return showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: NewGameDialog(currentState: currentState, onStarted: onStarted),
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

  String _formatTimeLimit(TimeLimit limit, AppStrings s) {
    if (limit == TimeLimit.unlimited) return s.unlimitedTime;
    final mins = limit.seconds ~/ 60;
    return switch (s.lang) {
      AppLanguage.vi => '$mins phút',
      AppLanguage.en => '$mins min',
      AppLanguage.zhHans => '$mins 分钟',
      AppLanguage.zhHant => '$mins 分鐘',
    };
  }

  Widget _buildStyledChip({
    required String label,
    required bool selected,
    required BoolCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Colors.white70,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: selected,
      onSelected: onSelected,
      selectedColor: Colors.amber.shade700,
      backgroundColor: const Color(0xFF2C1E12),
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected ? Colors.amberAccent : Colors.white24,
        width: selected ? 1.5 : 1.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.currentState.language);

    return AlertDialog(
      backgroundColor: const Color(0xFF3E2716),
      title: Text(
        s.newGameSetup,
        style: TextStyle(
          color: Colors.amber.shade100,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.gameModeLabel,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildStyledChip(
                  label: s.vsAiMode,
                  selected: _selectedMode == GameMode.vsAi,
                  onSelected: (_) =>
                      setState(() => _selectedMode = GameMode.vsAi),
                ),
                _buildStyledChip(
                  label: s.twoPlayersMode,
                  selected: _selectedMode == GameMode.twoPlayers,
                  onSelected: (_) =>
                      setState(() => _selectedMode = GameMode.twoPlayers),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_selectedMode == GameMode.vsAi) ...[
              Text(
                s.chooseColorLabel,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildStyledChip(
                    label: s.redSide,
                    selected: _selectedSide == Side.red,
                    onSelected: (_) => setState(() => _selectedSide = Side.red),
                  ),
                  _buildStyledChip(
                    label: s.blackSide,
                    selected: _selectedSide == Side.black,
                    onSelected: (_) =>
                        setState(() => _selectedSide = Side.black),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                s.firstTurnLabel,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildStyledChip(
                    label: s.playerFirst,
                    selected: _isPlayerFirst,
                    onSelected: (_) => setState(() => _isPlayerFirst = true),
                  ),
                  _buildStyledChip(
                    label: s.aiFirst,
                    selected: !_isPlayerFirst,
                    onSelected: (_) => setState(() => _isPlayerFirst = false),
                  ),
                ],
              ),
            ] else ...[
              Text(
                s.firstTurnLabel,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildStyledChip(
                    label: s.redSide,
                    selected: _selectedSide == Side.red,
                    onSelected: (_) => setState(() {
                      _selectedSide = Side.red;
                      _isPlayerFirst = true;
                    }),
                  ),
                  _buildStyledChip(
                    label: s.blackSide,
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
            Text(
              s.timeLimitLabel,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TimeLimit.values
                  .map(
                    (limit) => _buildStyledChip(
                      label: _formatTimeLimit(limit, s),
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
          child: Text(s.cancel, style: const TextStyle(color: Colors.white54)),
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
            widget.onStarted?.call();
          },
          child: Text(s.start),
        ),
      ],
    );
  }
}
