import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;
class NotificationService extends GetxService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  @override
  void onInit() {
    super.onInit();
    initializeWithoutPermission(); // ✅ No permission request here
    developer.log('NotificationService initialized', name: 'NotificationService');
  }

  Future<void> initializeWithoutPermission() async {
    try {
      // Configure local notifications
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.payload != null) {
            final data = jsonDecode(response.payload!);
            if (data['type'] == 'message') {
              final chatId = data['chatId'];
              Get.toNamed('/chatscreen', arguments: {'chatId': chatId});
            }
          }
        },
      );

      // Create Android notification channel
      const androidChannel = AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notifications',
        importance: Importance.high,
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(androidChannel);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background messages opened
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (message.data['type'] == 'message') {
          final chatId = message.data['chatId'];
          Get.toNamed('/chatscreen', arguments: {'chatId': chatId});
        }
      });

      // Handle initial message
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleForegroundMessage(initialMessage);
      }
    } catch (e) {
      developer.log('Error initializing NotificationService: $e', name: 'NotificationService');
      Get.snackbar('Error', 'Failed to initialize notifications: $e');
    }
  }

  /// ✅ Call this only when you're ready to ask for permission
  Future<void> requestNotificationPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      developer.log('Notification permissions granted', name: 'NotificationService');
    } else {
      developer.log('Notification permissions denied', name: 'NotificationService');
    }

    if (Platform.isAndroid) {
      final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      const androidDetails = AndroidNotificationDetails(
        'high_importance_channel',
        'High Importance Notifications',
        importance: Importance.high,
        icon: '@mipmap/ic_launcher',
      );
      const iosDetails = DarwinNotificationDetails();

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      String body = notification.body ?? '';
      if (data['messageType'] == 'image') {
        body = 'You received an image';
      } else if (data['messageType'] == 'video') {
        body = 'You received a video';
      }

      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        body,
        notificationDetails,
        payload: jsonEncode(data),
      );
    }
  }
}
