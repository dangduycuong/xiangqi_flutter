import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_bloc.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_event.dart';
import 'package:xiangqi_flutter/presentation/widgets/about_game_dialog.dart';
import 'package:xiangqi_flutter/presentation/widgets/wooden_game_widgets.dart';

class HomeTopBar extends StatelessWidget {
  final AppLanguage language;
  final bool isSoundEnabled;

  const HomeTopBar({
    super.key,
    required this.language,
    required this.isSoundEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              WoodenCircleButton(
                icon: isSoundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                onPressed: () =>
                    context.read<GameBloc>().add(const SoundToggled()),
              ),
              const SizedBox(width: 10),
              WoodenCircleButton(
                icon: Icons.info_outline_rounded,
                onPressed: () => AboutGameDialog.show(context, language),
              ),
            ],
          ),
          PopupMenuButton<AppLanguage>(
            color: const Color(0xFF3E2716),
            onSelected: (lang) =>
                context.read<GameBloc>().add(LanguageChanged(lang)),
            itemBuilder: (_) => AppLanguage.values
                .map(
                  (lang) => PopupMenuItem(
                    value: lang,
                    child: Row(
                      children: [
                        Text(lang.flag, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(
                          lang.label,
                          style: TextStyle(
                            color: lang == language
                                ? Colors.amberAccent
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [WoodenColors.woodLight, WoodenColors.woodMid],
                ),
                border: Border.all(color: WoodenColors.goldBorder, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black38,
                    offset: Offset(0, 3),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                '${language.flag} ${language.label}',
                style: const TextStyle(
                  color: WoodenColors.textDarkBrown,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
