import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class OcrService {
  final TextRecognizer _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final ImagePicker _picker = ImagePicker();

  static final _platePatterns = [
    RegExp(r'\b\d{2}[-\s]?\d{3}[-\s]?\d{2}\b'),
    RegExp(r'\b\d{3}[-\s]?\d{2}[-\s]?\d{3}\b'),
    RegExp(r'\b\d{7,8}\b'),
  ];

  Future<String?> extractPlateFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognized = await _recognizer.processImage(inputImage);
      for (final pattern in _platePatterns) {
        final match = pattern.firstMatch(recognized.text.replaceAll(' ', ''));
        if (match != null) {
          final digits = match.group(0)!.replaceAll(RegExp(r'[-\s]'), '');
          return _formatPlate(digits);
        }
      }
      return null;
    } catch (e) { return null; }
  }

  String _formatPlate(String digits) {
    if (digits.length == 7) return '${digits.substring(0,2)}-${digits.substring(2,5)}-${digits.substring(5,7)}';
    if (digits.length == 8) return '${digits.substring(0,3)}-${digits.substring(3,5)}-${digits.substring(5,8)}';
    return digits;
  }

  Future<File?> pickImageFromCamera() async {
    final xFile = await _picker.pickImage(source: ImageSource.camera, imageQuality: 90);
    return xFile != null ? File(xFile.path) : null;
  }

  Future<File?> pickImageFromGallery() async {
    final xFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    return xFile != null ? File(xFile.path) : null;
  }

  void dispose() => _recognizer.close();
}
