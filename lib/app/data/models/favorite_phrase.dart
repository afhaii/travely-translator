/// PRD Section 4.5 categories for Favorite Phrases.
class FavoriteCategories {
  FavoriteCategories._();

  static const String all = 'All';
  static const List<String> values = [
    'General',
    'Hotel',
    'Restaurant',
    'Transportation',
    'Shopping',
    'Emergency',
  ];
}

/// Favorite phrase model matching the `favorite_phrases` table in PRD Section 8.2.
class FavoritePhrase {
  const FavoritePhrase({
    required this.id,
    required this.userId,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int userId;
  final String sourceText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;

  FavoritePhrase copyWith({
    int? id,
    int? userId,
    String? sourceText,
    String? translatedText,
    String? sourceLanguage,
    String? targetLanguage,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FavoritePhrase(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory FavoritePhrase.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return FavoritePhrase(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      sourceText: (json['source_text'] as String?) ?? '',
      translatedText: (json['translated_text'] as String?) ?? '',
      sourceLanguage: (json['source_language'] as String?) ?? 'English',
      targetLanguage: (json['target_language'] as String?) ?? 'Indonesian',
      category: _normalizeCategory(json['category'] as String?),
      createdAt: _parseDate(json['created_at']) ?? now,
      updatedAt: _parseDate(json['updated_at']) ?? now,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'source_text': sourceText,
        'translated_text': translatedText,
        'source_language': sourceLanguage,
        'target_language': targetLanguage,
        'category': category,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static String _normalizeCategory(String? raw) {
    if (raw != null && FavoriteCategories.values.contains(raw)) {
      return raw;
    }
    return FavoriteCategories.values.first;
  }
}
