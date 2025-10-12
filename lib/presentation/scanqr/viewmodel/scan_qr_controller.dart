import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:silence/core/services/qr_service.dart';
import 'package:silence/presentation/scanqr/view/add_contact_screen.dart';

class QrController extends GetxController {
  final QrService service = QrService();
  final logger = Logger();

  RxString scannedValue = ''.obs;
  RxBool isScanning = true.obs;
  RxBool isFlashOn = false.obs;

  /// ✅ Called when QR detected (camera or gallery)
  void onDetect(String code) async {
    // Always reset scanning logic before parsing
    if (!isScanning.value) return;

    isScanning.value = false;
    scannedValue.value = code;

    logger.i("🔍 Raw QR Code Data:\n$code");

    final contactData = _parseQrData(code);

    logger.i("""
📦 Parsed Contact Data:
- Name: ${contactData['name']}
- Phone: ${contactData['phone']}
""");

    // ✅ Navigate and reset scanning after returning
    await Get.to(() => AddContactScreen(
          name: contactData['name'] ?? '',
          phone: contactData['phone'] ?? '',
        ));

    // When user comes back to this screen, allow scanning again
    resetScan();
    service.resumeCamera(); // Resume camera if paused
  }

  /// ✅ Smart QR data parser (supports VCARD, MECARD, plain text)
  Map<String, String> _parseQrData(String data) {
    String name = "Unknown";
    String phone = "";

    final normalized = data.trim();
    logger.d("🧩 Normalized data:\n$normalized");

    if (normalized.toUpperCase().startsWith("BEGIN:VCARD")) {
      final lines = normalized.split(RegExp(r'\r?\n'));
      for (final line in lines) {
        if (line.toUpperCase().startsWith("FN:")) {
          name = line.split(":").last.trim();
        } else if (RegExp(r'^TEL', caseSensitive: false).hasMatch(line)) {
          final parts = line.split(':');
          if (parts.length > 1 && parts.last.trim().isNotEmpty) {
            phone = parts.last.trim();
          }
        }
      }
    } else if (normalized.toUpperCase().startsWith("MECARD:")) {
      final fields = normalized.substring(7).split(";");
      for (final f in fields) {
        if (f.toUpperCase().startsWith("N:")) {
          name = f.split(":").last.trim();
        } else if (RegExp(r'^TEL', caseSensitive: false).hasMatch(f)) {
          final parts = f.split(':');
          if (parts.length > 1 && parts.last.trim().isNotEmpty) {
            phone = parts.last.trim();
          }
        }
      }
    } else {
      final nameMatch = RegExp(r'(?:Name|Contact|N)\s*[:\-]?\s*([A-Za-z\s]+)').firstMatch(normalized);
      final phoneMatch = RegExp(r'(\+?\d[\d\s\-]{6,})').firstMatch(normalized);

      if (nameMatch != null) name = nameMatch.group(1)!.trim();
      if (phoneMatch != null) phone = phoneMatch.group(1)!.replaceAll(RegExp(r'\s+'), '');
    }

    return {'name': name, 'phone': phone};
  }

  /// ✅ Scans QR from gallery
  Future<void> scanFromGallery() async {
    try {
      // Reset scanning each time before gallery scan
      resetScan();

      final result = await service.scanFromGallery();

      if (result != null) {
        logger.i("🖼️ Gallery scan result: $result");
        isScanning.value = true; // Ensure detection allowed
        onDetect(result);
      } else {
        Get.snackbar("No QR Found", "Please select a valid QR code image");
      }
    } catch (e) {
      logger.e("❌ Error scanning from gallery: $e");
      Get.snackbar("Error", "Failed to scan QR from gallery");
    }
  }

  Future<void> toggleFlash() async {
    await service.toggleFlash();
    isFlashOn.value = !isFlashOn.value;
  }

  Future<void> switchCamera() async {
    await service.switchCamera();
  }

  /// ✅ Reset scanning flags
  void resetScan() {
    scannedValue.value = '';
    isScanning.value = true;
  }

  @override
  void onClose() {
    service.dispose();
    super.onClose();
  }
}
