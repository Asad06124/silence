import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrService {
  final MobileScannerController cameraController = MobileScannerController();

  /// Access the scanner controller
  MobileScannerController get controller => cameraController;

  /// Resume the camera after a scan or when coming back to the screen
  void resumeCamera() {
    try {
      cameraController.start();
      print('📸 Camera resumed');
    } catch (e) {
      print('❌ Failed to resume camera: $e');
    }
  }

  /// Pause the camera when navigating away or processing scan
  void pauseCamera() {
    try {
      cameraController.stop();
      print('📸 Camera paused');
    } catch (e) {
      print('❌ Failed to pause camera: $e');
    }
  }

  /// Toggle flash on/off
  Future<void> toggleFlash() async {
    await cameraController.toggleTorch();
  }

  /// Switch between front and back cameras
  Future<void> switchCamera() async {
    await cameraController.switchCamera();
  }

  /// Scan QR code from a gallery image
  Future<String?> scanFromGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return null;

      final file = File(pickedFile.path);
      final BarcodeCapture? result =
          await cameraController.analyzeImage(file.path);

      if (result == null || result.barcodes.isEmpty) return null;

      final value = result.barcodes.first.rawValue;
      print('✅ Scanned from gallery: $value');
      return value;
    } catch (e) {
      print('❌ Error scanning from gallery: $e');
      return null;
    }
  }

  void dispose() {
    cameraController.dispose();
  }
}
