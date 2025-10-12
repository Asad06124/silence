import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrService {
  final MobileScannerController cameraController = MobileScannerController();

  /// Switch between front/back cameras
  Future<void> switchCamera() async {
    await cameraController.switchCamera();
  }

  /// Toggle flashlight
  Future<void> toggleFlash() async {
    await cameraController.toggleTorch();
  }

  /// Pick QR code image from gallery and analyze it
Future<String?> scanFromGallery() async {
  try {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return null;

    final file = File(pickedFile.path);
    final result = await cameraController.analyzeImage(file.path);

    // Fix: use barcodes list instead of rawValue
    return result?.barcodes.isNotEmpty == true
        ? result!.barcodes.first.rawValue
        : null;
  } catch (e) {
    print('Error scanning from gallery: $e');
    return null;
  }
}


  void dispose() {
    cameraController.dispose();
  }
}
