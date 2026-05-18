import '../utils/money_format.dart';

class ProfileSettings {
  static const defaultName = 'Usuario';
  static const spanish = 'Español';
  static const english = 'English';

  static const themeSystem = 'system';
  static const themeLight = 'light';
  static const themeDark = 'dark';

  String name;
  String language;
  String themeMode;
  String currencyCode;

  ProfileSettings({
    required this.name,
    required String? language,
    String? themeMode,
    String? currencyCode,
  }) : language = normalizeLanguage(language),
       themeMode = normalizeThemeMode(themeMode),
       currencyCode = normalizeCurrencyCode(currencyCode);

  static String normalizeLanguage(String? value) {
    final raw = (value ?? spanish).trim();
    if (raw.toLowerCase() == 'english') return english;
    if (raw == 'Espa\u00C3\u00B1ol' ||
        raw == 'Espa?ol' ||
        raw == 'Espa\u00C3\u0192\u00C2\u00B1ol') {
      return spanish;
    }
    if (raw.toLowerCase().startsWith('espa')) return spanish;
    return spanish;
  }

  static String normalizeThemeMode(String? value) {
    final raw = (value ?? themeSystem).trim().toLowerCase();
    if (raw == themeLight) return themeLight;
    if (raw == themeDark) return themeDark;
    return themeSystem;
  }

  static String normalizeCurrencyCode(String? value) {
    return CdbCurrencies.normalizeCode(value);
  }

  bool get isEnglish => language == english;

  Map<String, dynamic> toJson() => {
    'name': name,
    'language': language,
    'themeMode': themeMode,
    'currencyCode': currencyCode,
  };

  factory ProfileSettings.fromJson(Map<String, dynamic> json) {
    return ProfileSettings(
      name: json['name'] as String? ?? defaultName,
      language: json['language'] as String?,
      themeMode: json['themeMode'] as String?,
      currencyCode: json['currencyCode'] as String?,
    );
  }
}
