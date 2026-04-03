// lib/core/services/firebase_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();

  FirebaseService._();

  final FirebaseAuth auth = FirebaseAuth.instance;

  Future<void> initialize() async {
    // Any additional setup if needed (e.g., emulator settings for testing)
  }
}