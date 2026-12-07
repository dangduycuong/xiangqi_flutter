import 'package:material_ui/material_ui.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_state.dart';
import 'package:xiangqi_flutter/presentation/widgets/new_game/wooden_option_tile.dart';

class TimeLimitSelector extends StatelessWidget {
  final TimeLimit selectedTimeLimit;
  final AppStrings strings;
  final ValueChanged<TimeLimit> onChanged;

  const TimeLimitSelector({
    super.key,
    required this.selectedTimeLimit,
    required this.strings,
    required this.onChanged,
  });

  String _formatTimeLimit(TimeLimit limit) {
    if (limit == TimeLimit.unlimited) return strings.unlimitedTime;
    final mins = limit.seconds ~/ 60;
    return switch (strings.lang) {
      AppLanguage.vi => '$mins phút',
      AppLanguage.en => '$mins min',
      AppLanguage.zhHans => '$mins 分钟',
      AppLanguage.zhHant => '$mins 分鐘',
      AppLanguage.ja => '$mins 分',
      AppLanguage.ko => '$mins분',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SymmetricOptionRow(
          left: WoodenOptionTile(
            label: _formatTimeLimit(TimeLimit.unlimited),
            selected: selectedTimeLimit == TimeLimit.unlimited,
            onTap: () => onChanged(TimeLimit.unlimited),
          ),
          right: WoodenOptionTile(
            label: _formatTimeLimit(TimeLimit.min10),
            selected: selectedTimeLimit == TimeLimit.min10,
            onTap: () => onChanged(TimeLimit.min10),
          ),
        ),
        const SizedBox(height: 8),
        SymmetricOptionRow(
          left: WoodenOptionTile(
            label: _formatTimeLimit(TimeLimit.min15),
            selected: selectedTimeLimit == TimeLimit.min15,
            onTap: () => onChanged(TimeLimit.min15),
          ),
          right: WoodenOptionTile(
            label: _formatTimeLimit(TimeLimit.min30),
            selected: selectedTimeLimit == TimeLimit.min30,
            onTap: () => onChanged(TimeLimit.min30),
          ),
        ),
      ],
    );
  }
}
