import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ScanQrScreen extends StatelessWidget {
  const ScanQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header with curve bottom
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            child: Container(
              width: double.infinity,
              color: Theme.of(context).primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
              child: SafeArea(
                bottom: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back icon
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 26),
                    ),
                    // Title
                    const Text(
                      "Scan QR Code",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    // Image icon button
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.image,
                          color: Colors.white, size: 26),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // SVG icon under header
          SvgPicture.asset(
            "assets/icons/qr_scan.svg",
            height: 60,
            width: 60,
          ),

          const SizedBox(height: 20),

          // Texts
          const Text(
            "Position QR code in frame",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Hold your device steady and align the QR code",
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 20),

          // QR Code container
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.purple, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              "assets/images/sample_qr.png",
              height: 200,
              width: 200,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 30),

          // Bottom row with camera & scan icons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Camera icon button
              CircleAvatar(
                radius: 28,
                backgroundColor: Theme.of(context).primaryColor,
                child: SvgPicture.asset(
                  "assets/icons/rotate_camera.svg",
                  color: Colors.white,
                  height: 26,
                ),
              ),
              const SizedBox(width: 20),
              // Scan icon button
              CircleAvatar(
                radius: 28,
                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                child: SvgPicture.asset(
                  "assets/icons/scan_button.svg",
                  color: Theme.of(context).primaryColor,
                  height: 26,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
