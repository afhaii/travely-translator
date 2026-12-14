enum OcrSource { camera, gallery }

class OcrResult {
  const OcrResult({
    required this.extractedText,
    required this.sourceLabel,
    this.imagePath,
  });

  final String extractedText;
  final String sourceLabel;
  final String? imagePath;
}

/// OCR contract to be implemented with Google ML Kit Text Recognition by Erge.
abstract class OcrService {
  Future<OcrResult?> scanText(OcrSource source);
}

/// Mock OCR implementation providing sample travel sign & menu text.
class MockOcrService implements OcrService {
  @override
  Future<OcrResult?> scanText(OcrSource source) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (source == OcrSource.camera) {
      return const OcrResult(
        extractedText: 'Where is the nearest hotel?',
        sourceLabel: 'Camera capture',
      );
    }
    return const OcrResult(
      extractedText: 'A table for two, please.',
      sourceLabel: 'Gallery sample',
    );
  }
}
