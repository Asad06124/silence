// import 'package:get/get.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart';

// // Use a distinct name for the contact class to avoid conflicts with 
// // internal mobile_scanner types.
// class ScannedContactInfo {
//   final String name;
//   final String phone;
//   final String email;

//   ScannedContactInfo({required this.name, required this.phone, required this.email});

//   @override
//   String toString() => 'Name: $name\nPhone: $phone\nEmail: $email';
// }

// class ScanQrController extends GetxController {
//   // === Scanner Configuration and State ===
//   final MobileScannerController scannerController = MobileScannerController(
//     formats: const [BarcodeFormat.qrCode], 
//   );

//   // State Observables
//   final isFlashOn = false.obs;
//   final isScanning = true.obs;
//   final scanResultData = Rxn<String>(); // Raw text result
//   final contactInfo = Rxn<ScannedContactInfo>(); // Parsed contact info

//   // === Lifecycle and Initialization ===

//   @override
//   void onInit() {
//     super.onInit();
//     _checkPermissionsAndStart();
//   }
  
//   // Checks for permissions and starts the camera
//   Future<void> _checkPermissionsAndStart() async {
//     final status = await Permission.camera.request();
//     if (!status.isGranted) {
//       Get.snackbar(
//         'Permission Required', 
//         'Camera access is needed to scan QR codes.',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     }
//   }

//   // === Core Scanning Logic ===

//   /// Called automatically by MobileScanner when a QR code is detected.
//   void onQrDetected(BarcodeCapture capture) {
//     if (!isScanning.value) return;
    
//     final barcode = capture.barcodes.firstOrNull;

//     if (barcode != null && barcode.rawValue != null) {
//       final String rawValue = barcode.rawValue!;
      
//       // Successfully scanned, stop continuous camera processing
//       isScanning.value = false; 

//       scanResultData.value = rawValue;
//       contactInfo.value = _parseRawQrData(rawValue);
      
//       scannerController.stop(); // Stop the camera for live scan confirmation
      
//       Get.snackbar(
//         'QR Code Detected', 
//         'Ready to save contact info. Press the checkmark to confirm.',
//         snackPosition: SnackPosition.TOP,
//         duration: const Duration(seconds: 4),
//       );
//     }
//   }

//   /// Reset the scanner to allow scanning a new code
//   void resetScanner() {
//     isScanning.value = true;
//     scanResultData.value = null;
//     contactInfo.value = null;
//     scannerController.start(); // Restart the camera feed
//   }
  
//   // === UI Actions ===

//   /// Toggles the front/back camera
//   void toggleCamera() {
//     scannerController.switchCamera();
//   }

//   /// Toggles the camera flash
//   void toggleFlash() {
//     scannerController.toggleTorch();
//     isFlashOn.value = !isFlashOn.value;
//   }
  
//   /// Confirms the scan result or resets the scanner.
//   void confirmScanResult() {
//     if (contactInfo.value != null) {
//       // SUCCESS STATE: Process the contact info
//       Get.snackbar(
//         'Confirmed!', 
//         'Contact for ${contactInfo.value!.name} has been processed.',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//       resetScanner();
//     } else {
//       // SCANNING STATE: Reset to clear any previous state and ensure camera is running
//       resetScanner();
//       Get.snackbar(
//         'Scanning Restarted', 
//         'Live camera is active.',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     }
//   }

//   /// Picks a QR code image from the device gallery
//   Future<void> scanFromGallery() async {
//     final picker = ImagePicker();
//     final XFile? image = await picker.pickImage(source: ImageSource.gallery);

//     if (image != null) {
//       // CRITICAL FIX: The scanImage method is not available in your current mobile_scanner version.
//       // We must skip the decoding step here to allow compilation.
//       Get.snackbar(
//         'Gallery Scan Limitation', 
//         'File decoding is not supported by your current package version. Please update "mobile_scanner" or use "zxing_mobile" for this feature.',
//         snackPosition: SnackPosition.TOP,
//         duration: const Duration(seconds: 5),
//       );
      
//       // If the feature were available, the code would look like this:
//       /*
//       final result = await scannerController.scanImage(image.path); 
//       if (result != null && result.rawValue != null) {
//         // ... success logic ...
//       }
//       */
//     }
//   }
  
//   // === Utility and Cleanup ===

//   ScannedContactInfo _parseRawQrData(String rawData) {
//     if (rawData.contains('http')) {
//       return ScannedContactInfo(name: 'Web Link', phone: 'N/A', email: rawData);
//     }
//     return ScannedContactInfo(
//       name: 'User Scanned Contact',
//       phone: rawData.length > 10 ? rawData.substring(0, 10) : 'N/A',
//       email: rawData.contains('@') ? rawData : 'unknown@contact.com',
//     );
//   }

//   @override
//   void onClose() {
//     scannerController.dispose();
//     super.onClose();
//   }
// }
