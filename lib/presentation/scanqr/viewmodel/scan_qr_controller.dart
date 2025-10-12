import 'package:get/get.dart';
import 'package:silence/core/services/qr_service.dart';


class QrController extends GetxController {
  final QrService service = QrService();

  RxString scannedValue = ''.obs;
  RxBool isScanning = true.obs;
  RxBool isFlashOn = false.obs;

  /// Called when a QR code is detected
  void onDetect(String code) {
    if (!isScanning.value) return;
    scannedValue.value = code;
    isScanning.value = false;
  }

  /// Reset scanning state to scan again
  void resetScan() {
    scannedValue.value = '';
    isScanning.value = true;
  }

  /// Pick QR image from gallery
  Future<void> scanFromGallery() async {
    final result = await service.scanFromGallery();
    if (result != null) {
      onDetect(result);
    }
  }

  /// Toggle camera flash
  Future<void> toggleFlash() async {
    await service.toggleFlash();
    isFlashOn.value = !isFlashOn.value;
  }

  /// Switch between front/rear camera
  Future<void> switchCamera() async {
    await service.switchCamera();
  }

  @override
  void onClose() {
    service.dispose();
    super.onClose();
  }
}
