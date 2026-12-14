/// Typed domain exceptions shared across services and controllers.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Session expired. Please log in again.',
  ]);
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Check your API connection and try again.',
  ]);
}

class UnsupportedLanguageException extends AppException {
  const UnsupportedLanguageException(this.languageName)
      : super('Try Indonesian, Japanese, Thai, French, or Spanish.');

  final String languageName;
}

class ModelNotDownloadedException extends AppException {
  const ModelNotDownloadedException({
    required this.languageCode,
    required this.languageName,
    required this.sizeMb,
  }) : super('$languageName model needs to be downloaded before translating.');

  final String languageCode;
  final String languageName;
  final int sizeMb;
}
