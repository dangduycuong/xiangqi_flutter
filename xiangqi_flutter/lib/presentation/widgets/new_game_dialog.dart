import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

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
      AppLanguage.ja => '$mins 分',
      AppLanguage.ko => '$mins분',
    };
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: WoodenColors.textDarkBrown,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildWoodenOption({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? activeBadgeColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [WoodenColors.woodLight, WoodenColors.woodMid],
                )
              : null,
          color: selected ? null : const Color(0xFFE7D0A9),
          border: Border.all(
            color: selected
                ? (activeBadgeColor ?? const Color(0xFF8E1C1C))
                : WoodenColors.woodMid.withValues(alpha: 0.55),
            width: selected ? 2.2 : 1.2,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Colors.black26,
                    offset: Offset(0, 3),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 16,
              color: selected
                  ? (activeBadgeColor ?? const Color(0xFF8E1C1C))
                  : WoodenColors.woodDark.withValues(alpha: 0.55),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: WoodenColors.textDarkBrown,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSymmetricPair(Widget left, Widget right) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.currentState.language);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              decoration: BoxDecoration(
                color: WoodenColors.panelCream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: WoodenColors.woodMid, width: 5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black87,
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        s.newGameSetup,
                        style: const TextStyle(
                          color: WoodenColors.textDarkBrown,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'serif',
                        ),
                      ),
                    ),
                    const Divider(color: WoodenColors.woodMid, height: 22),

                    _buildSectionTitle(s.gameModeLabel),
                    _buildSymmetricPair(
                      _buildWoodenOption(
                        label: s.vsAiMode,
                        selected: _selectedMode == GameMode.vsAi,
                        onTap: () =>
                            setState(() => _selectedMode = GameMode.vsAi),
                      ),
                      _buildWoodenOption(
                        label: s.twoPlayersMode,
                        selected: _selectedMode == GameMode.twoPlayers,
                        onTap: () =>
                            setState(() => _selectedMode = GameMode.twoPlayers),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_selectedMode == GameMode.vsAi) ...[
                      _buildSectionTitle(s.chooseColorLabel),
                      _buildSymmetricPair(
                        _buildWoodenOption(
                          label: s.redSide,
                          selected: _selectedSide == Side.red,
                          activeBadgeColor: const Color(0xFFB71C1C),
                          onTap: () => setState(() => _selectedSide = Side.red),
                        ),
                        _buildWoodenOption(
                          label: s.blackSide,
                          selected: _selectedSide == Side.black,
                          activeBadgeColor: const Color(0xFF1E1E1E),
                          onTap: () =>
                              setState(() => _selectedSide = Side.black),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSectionTitle(s.firstTurnLabel),
                      _buildSymmetricPair(
                        _buildWoodenOption(
                          label: s.playerFirst,
                          selected: _isPlayerFirst,
                          onTap: () => setState(() => _isPlayerFirst = true),
                        ),
                        _buildWoodenOption(
                          label: s.aiFirst,
                          selected: !_isPlayerFirst,
                          onTap: () => setState(() => _isPlayerFirst = false),
                        ),
                      ),
                    ] else ...[
                      _buildSectionTitle(s.firstTurnLabel),
                      _buildSymmetricPair(
                        _buildWoodenOption(
                          label: s.redSide,
                          selected: _selectedSide == Side.red,
                          activeBadgeColor: const Color(0xFFB71C1C),
                          onTap: () => setState(() {
                            _selectedSide = Side.red;
                            _isPlayerFirst = true;
                          }),
                        ),
                        _buildWoodenOption(
                          label: s.blackSide,
                          selected: _selectedSide == Side.black,
                          activeBadgeColor: const Color(0xFF1E1E1E),
                          onTap: () => setState(() {
                            _selectedSide = Side.black;
                            _isPlayerFirst = true;
                          }),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildSectionTitle(s.timeLimitLabel),
                    _buildSymmetricPair(
                      _buildWoodenOption(
                        label: _formatTimeLimit(TimeLimit.unlimited, s),
                        selected: _selectedTimeLimit == TimeLimit.unlimited,
                        onTap: () => setState(
                          () => _selectedTimeLimit = TimeLimit.unlimited,
                        ),
                      ),
                      _buildWoodenOption(
                        label: _formatTimeLimit(TimeLimit.min10, s),
                        selected: _selectedTimeLimit == TimeLimit.min10,
                        onTap: () => setState(
                          () => _selectedTimeLimit = TimeLimit.min10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSymmetricPair(
                      _buildWoodenOption(
                        label: _formatTimeLimit(TimeLimit.min15, s),
                        selected: _selectedTimeLimit == TimeLimit.min15,
                        onTap: () => setState(
                          () => _selectedTimeLimit = TimeLimit.min15,
                        ),
                      ),
                      _buildWoodenOption(
                        label: _formatTimeLimit(TimeLimit.min30, s),
                        selected: _selectedTimeLimit == TimeLimit.min30,
                        onTap: () => setState(
                          () => _selectedTimeLimit = TimeLimit.min30,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    GestureDetector(
                      onTap: () {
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
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFB71C1C), Color(0xFF7F0000)],
                          ),
                          border: Border.all(
                            color: WoodenColors.goldBorder,
                            width: 2.2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black38,
                              offset: Offset(0, 4),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              color: Color(0xFFFFECB3),
                              size: 24,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              s.start,
                              style: const TextStyle(
                                color: Color(0xFFFFECB3),
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -12,
              right: -10,
              child: WoodenCircleButton(
                icon: Icons.close_rounded,
                size: 40,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
