/// Language descriptor used by language detection, translation, and picker UI.
class LanguageModel {
  const LanguageModel({
    required this.code,
    required this.name,
    required this.nativeName,
    this.isSuggested = false,
    this.isSupported = true,
    this.modelSizeMb = 18,
    this.ttsLocale = 'en-US',
  });

  final String code;
  final String name;
  final String nativeName;
  final bool isSuggested;
  final bool isSupported;
  final int modelSizeMb;
  final String ttsLocale;

  /// Canonical catalog aligned with `Core — Language Selection.png` and
  /// `State — Unsupported Language.png`.
  static const List<LanguageModel> catalog = [
    LanguageModel(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      isSuggested: true,
      modelSizeMb: 16,
      ttsLocale: 'en-US',
    ),
    LanguageModel(
      code: 'id',
      name: 'Indonesian',
      nativeName: 'Bahasa Indonesia',
      isSuggested: true,
      modelSizeMb: 18,
      ttsLocale: 'id-ID',
    ),
    LanguageModel(
      code: 'ja',
      name: 'Japanese',
      nativeName: '日本語',
      isSuggested: true,
      modelSizeMb: 24,
      ttsLocale: 'ja-JP',
    ),
    LanguageModel(
      code: 'th',
      name: 'Thai',
      nativeName: 'ไทย',
      isSuggested: true,
      modelSizeMb: 20,
      ttsLocale: 'th-TH',
    ),
    LanguageModel(
      code: 'fr',
      name: 'French',
      nativeName: 'Français',
      modelSizeMb: 19,
      ttsLocale: 'fr-FR',
    ),
    LanguageModel(
      code: 'es',
      name: 'Spanish',
      nativeName: 'Español',
      modelSizeMb: 19,
      ttsLocale: 'es-ES',
    ),
    LanguageModel(
      code: 'ko',
      name: 'Korean',
      nativeName: '한국어',
      modelSizeMb: 22,
      ttsLocale: 'ko-KR',
    ),
    LanguageModel(
      code: 'tlh',
      name: 'Klingon',
      nativeName: 'tlhIngan Hol',
      isSupported: false,
      modelSizeMb: 0,
      ttsLocale: '',
    ),
  ];

  static LanguageModel byCode(String code) {
    return catalog.firstWhere(
      (lang) => lang.code == code,
      orElse: () => catalog.first,
    );
  }

  static LanguageModel? findByNameOrCode(String value) {
    final normalized = value.trim().toLowerCase();
    for (final lang in catalog) {
      if (lang.code.toLowerCase() == normalized ||
          lang.name.toLowerCase() == normalized ||
          lang.nativeName.toLowerCase() == normalized) {
        return lang;
      }
    }
    return null;
  }
}
