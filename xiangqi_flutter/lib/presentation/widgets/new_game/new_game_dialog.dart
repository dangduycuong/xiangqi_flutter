import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/domain/entities/piece.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game/start_game_button.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game/time_limit_selector.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game/wooden_option_tile.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class NewGameDialog extends StatefulWidget {
  final GameState currentState;
  final AppLanguage language;
  final VoidCallback? onStarted;
  final bool? forcedMysteryMode;

  const NewGameDialog({
    super.key,
    required this.currentState,
    required this.language,
    this.onStarted,
    this.forcedMysteryMode,
  });

  static Future<void> show(
    BuildContext context,
    GameState currentState, {
    required AppLanguage language,
    VoidCallback? onStarted,
    bool? forcedMysteryMode,
  }) {
    return showDialog(
      context: context,
      builder: (_) => NewGameDialog(
        currentState: currentState,
        language: language,
        onStarted: onStarted,
        forcedMysteryMode: forcedMysteryMode,
      ),
    );
  }

  @override
  State<NewGameDialog> createState() => _NewGameDialogState();
}

class _NewGameDialogState extends State<NewGameDialog> {
  late GameMode _selectedMode;
  late bool _isMysteryMode;
  late Side _selectedSide;
  late bool _isPlayerFirst;
  late TimeLimit _selectedTimeLimit;

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.currentState.gameMode;
    _isMysteryMode =
        widget.forcedMysteryMode ?? widget.currentState.isMysteryMode;
    _selectedSide = widget.currentState.playerSide;
    _isPlayerFirst = widget.currentState.isPlayerFirst;
    _selectedTimeLimit = widget.currentState.timeLimit;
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

  void _handleStartGame() {
    Navigator.pop(context);
    context.read<GameBloc>().add(
      GameStarted(
        gameMode: _selectedMode,
        isMysteryMode: _isMysteryMode,
        playerSide: _selectedSide,
        isPlayerFirst: _selectedMode == GameMode.twoPlayers
            ? true
            : _isPlayerFirst,
        timeLimit: _selectedTimeLimit,
      ),
    );
    widget.onStarted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);
    final dialogTitle = widget.forcedMysteryMode == null
        ? s.newGameSetup
        : (widget.forcedMysteryMode!
              ? switch (widget.language) {
                  AppLanguage.vi => 'Tạo Ván Cờ Úp',
                  AppLanguage.zhHans => '新建揭棋对局',
                  AppLanguage.zhHant => '新建揭棋對局',
                  AppLanguage.ja => '暗棋の新規対局',
                  AppLanguage.ko => '암기 새 대국',
                  AppLanguage.en => 'New Mystery Game',
                }
              : switch (widget.language) {
                  AppLanguage.vi => 'Tạo Ván Cờ Tướng',
                  AppLanguage.zhHans => '新建传统象棋',
                  AppLanguage.zhHant => '新建傳統象棋',
                  AppLanguage.ja => '通常対局の設定',
                  AppLanguage.ko => '일반 장기 새 대국',
                  AppLanguage.en => 'New Standard Game',
                });

    final variantSectionTitle = switch (widget.language) {
      AppLanguage.vi => 'Thể loại cờ',
      AppLanguage.zhHans => '棋局类型',
      AppLanguage.zhHant => '棋局類型',
      AppLanguage.ja => 'ルール形式',
      AppLanguage.ko => '대국 방식',
      AppLanguage.en => 'Chess Variant',
    };
    final standardLabel = switch (widget.language) {
      AppLanguage.vi => 'Cờ Truyền Thống',
      AppLanguage.zhHans => '传统象棋',
      AppLanguage.zhHant => '傳統象棋',
      AppLanguage.ja => '通常対局',
      AppLanguage.ko => '일반 장기',
      AppLanguage.en => 'Standard',
    };
    final mysteryLabel = switch (widget.language) {
      AppLanguage.vi => 'Cờ Úp',
      AppLanguage.zhHans => '揭棋',
      AppLanguage.zhHant => '揭棋',
      AppLanguage.ja => '暗棋 (Mystery)',
      AppLanguage.ko => '암기 (Mystery)',
      AppLanguage.en => 'Mystery Xiangqi',
    };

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
                        dialogTitle,
                        style: const TextStyle(
                          color: WoodenColors.textDarkBrown,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'serif',
                        ),
                      ),
                    ),
                    const Divider(color: WoodenColors.woodMid, height: 22),

                    if (widget.forcedMysteryMode == null) ...[
                      _buildSectionTitle(variantSectionTitle),
                      SymmetricOptionRow(
                        left: WoodenOptionTile(
                          label: standardLabel,
                          selected: !_isMysteryMode,
                          onTap: () => setState(() => _isMysteryMode = false),
                        ),
                        right: WoodenOptionTile(
                          label: mysteryLabel,
                          selected: _isMysteryMode,
                          activeBadgeColor: const Color(0xFFB71C1C),
                          onTap: () => setState(() => _isMysteryMode = true),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    _buildSectionTitle(s.gameModeLabel),
                    SymmetricOptionRow(
                      left: WoodenOptionTile(
                        label: s.vsAiMode,
                        selected: _selectedMode == GameMode.vsAi,
                        onTap: () =>
                            setState(() => _selectedMode = GameMode.vsAi),
                      ),
                      right: WoodenOptionTile(
                        label: s.twoPlayersMode,
                        selected: _selectedMode == GameMode.twoPlayers,
                        onTap: () =>
                            setState(() => _selectedMode = GameMode.twoPlayers),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_selectedMode == GameMode.vsAi) ...[
                      _buildSectionTitle(s.chooseColorLabel),
                      SymmetricOptionRow(
                        left: WoodenOptionTile(
                          label: s.redSide,
                          selected: _selectedSide == Side.red,
                          activeBadgeColor: const Color(0xFFB71C1C),
                          onTap: () => setState(() => _selectedSide = Side.red),
                        ),
                        right: WoodenOptionTile(
                          label: s.blackSide,
                          selected: _selectedSide == Side.black,
                          activeBadgeColor: const Color(0xFF1E1E1E),
                          onTap: () =>
                              setState(() => _selectedSide = Side.black),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSectionTitle(s.firstTurnLabel),
                      SymmetricOptionRow(
                        left: WoodenOptionTile(
                          label: s.playerFirst,
                          selected: _isPlayerFirst,
                          onTap: () => setState(() => _isPlayerFirst = true),
                        ),
                        right: WoodenOptionTile(
                          label: s.aiFirst,
                          selected: !_isPlayerFirst,
                          onTap: () => setState(() => _isPlayerFirst = false),
                        ),
                      ),
                    ] else ...[
                      _buildSectionTitle(s.firstTurnLabel),
                      SymmetricOptionRow(
                        left: WoodenOptionTile(
                          label: s.redSide,
                          selected: _selectedSide == Side.red,
                          activeBadgeColor: const Color(0xFFB71C1C),
                          onTap: () => setState(() {
                            _selectedSide = Side.red;
                            _isPlayerFirst = true;
                          }),
                        ),
                        right: WoodenOptionTile(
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
                    TimeLimitSelector(
                      selectedTimeLimit: _selectedTimeLimit,
                      strings: s,
                      onChanged: (limit) =>
                          setState(() => _selectedTimeLimit = limit),
                    ),
                    const SizedBox(height: 22),
                    StartGameButton(label: s.start, onTap: _handleStartGame),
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
