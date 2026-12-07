import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';
import 'package:xiangqi_flutter/core/utils/sound_helper.dart';
import 'package:xiangqi_flutter/presentation/bloc/game_settings_storage.dart';
import 'package:xiangqi_flutter/presentation/bloc/settings/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState()) {
    _loadSavedSettings();
  }

  Future<void> _loadSavedSettings() async {
    final saved = await GameSettingsStorage.load();
    final nextLang = saved.language ?? state.language;
    final nextSound = saved.isSoundEnabled ?? state.isSoundEnabled;

    SoundHelper.isEnabled = nextSound;
    emit(state.copyWith(language: nextLang, isSoundEnabled: nextSound));
  }

  Future<void> changeLanguage(AppLanguage language) async {
    emit(state.copyWith(language: language));
    await GameSettingsStorage.saveLanguage(language);
  }

  Future<void> toggleSound() async {
    final nextSound = !state.isSoundEnabled;
    SoundHelper.isEnabled = nextSound;
    if (nextSound) {
      SoundHelper.playMove();
    }
    emit(state.copyWith(isSoundEnabled: nextSound));
    await GameSettingsStorage.saveSoundEnabled(nextSound);
  }
}
