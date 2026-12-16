import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'ocr_service.dart';

/// Opens the device camera/gallery and extracts text with on-device ML Kit OCR.
class GoogleMlKitOcrService implements OcrService {
  GoogleMlKitOcrService({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  @override
  Future<OcrResult?> scanText(OcrSource source) async {
    final image = await _imagePicker.pickImage(
      source: source == OcrSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 100,
    );

    // A null result means the user closed the picker without choosing an image.
    if (image == null) return null;

    final inputImage = InputImage.fromFilePath(image.path);
    final recognitions = <_ScriptRecognition>[];

    for (final script in const [
      TextRecognitionScript.latin,
      TextRecognitionScript.japanese,
      TextRecognitionScript.korean,
    ]) {
      final recognizer = TextRecognizer(script: script);
      try {
        final result = await recognizer.processImage(inputImage);
        final text = result.text.trim();
        if (text.isNotEmpty) {
          recognitions.add(_ScriptRecognition(script, text));
        }
      } finally {
        await recognizer.close();
      }
    }

    recognitions.sort((a, b) => b.score.compareTo(a.score));
    final extractedText = recognitions.isEmpty ? '' : recognitions.first.text;

    return OcrResult(
      extractedText: extractedText,
      sourceLabel: source == OcrSource.camera
          ? 'Camera capture'
          : 'Gallery image',
      imagePath: image.path,
    );
  }
}

class _ScriptRecognition {
  const _ScriptRecognition(this.script, this.text);

  final TextRecognitionScript script;
  final String text;

  int get score {
    final pattern = switch (script) {
      TextRecognitionScript.japanese => RegExp(r'[\u3040-\u30ff\u3400-\u9fff]'),
      TextRecognitionScript.korean => RegExp(
        r'[\u1100-\u11ff\u3130-\u318f\uac00-\ud7af]',
      ),
      _ => RegExp(r'[A-Za-z]'),
    };
    final scriptCharacters = pattern.allMatches(text).length;
    return scriptCharacters * 3 + text.length;
  }
}
