import 'package:equatable/equatable.dart';
import 'package:xiangqi_flutter/core/localization/app_strings.dart';

class SettingsState extends Equatable {
  final AppLanguage language;
  final bool isSoundEnabled;

  const SettingsState({
    this.language = AppLanguage.vi,
    this.isSoundEnabled = true,
  });

  SettingsState copyWith({AppLanguage? language, bool? isSoundEnabled}) {
    return SettingsState(
      language: language ?? this.language,
      isSoundEnabled: isSoundEnabled ?? this.isSoundEnabled,
    );
  }

  @override
  List<Object?> get props => [language, isSoundEnabled];
}
