enum AppLanguage {
  vi(code: 'vi', label: 'Tiếng Việt', flag: '🇻🇳'),
  en(code: 'en', label: 'English', flag: '🇺🇸'),
  zhHans(code: 'zh_Hans', label: '简体中文', flag: '🇨🇳'),
  zhHant(code: 'zh_Hant', label: '繁體中文', flag: '🇹🇼'),
  ja(code: 'ja', label: '日本語', flag: '🇯🇵'),
  ko(code: 'ko', label: '한국어', flag: '🇰🇷');

  final String code;
  final String label;
  final String flag;

  const AppLanguage({
    required this.code,
    required this.label,
    required this.flag,
  });
}
