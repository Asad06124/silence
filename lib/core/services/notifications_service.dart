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
    initialize();
    developer.log('NotificationService initialized', name: 'NotificationService');
  }

  Future<void> initialize() async {
    try {
      // Request notification permissions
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

      // Request Android notification permission (Android 13+)
      if (Platform.isAndroid) {
        final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      }

      // Configure local notifications
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // Handle tap on foreground notification
          if (response.payload != null) {
            final data = jsonDecode(response.payload!);
            if (data['type'] == 'message') {
              final chatId = data['chatId'];
              developer.log('Notification tapped, navigating to chat: $chatId', name: 'NotificationService');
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
        developer.log('Notification opened from background: ${message.messageId}', name: 'NotificationService');
        if (message.data['type'] == 'message') {
          final chatId = message.data['chatId'];
          Get.toNamed('/chatscreen', arguments: {'chatId': chatId});
        }
      });

      // Handle initial message (app opened from terminated state)
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        developer.log('Handling initial message: ${initialMessage.messageId}', name: 'NotificationService');
        _handleForegroundMessage(initialMessage);
      }
    } catch (e) {
      developer.log('Error initializing NotificationService: $e', name: 'NotificationService');
      Get.snackbar('Error', 'Failed to initialize notifications: $e', duration: const Duration(seconds: 5));
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification != null) {
      const androidChannel = AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notifications',
        importance: Importance.high,
      );

      // Configure Android notification details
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

      // Set notification body based on message type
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

      developer.log('Foreground notification displayed: ${message.messageId}', name: 'NotificationService');
    } else {
      developer.log('No notification payload in message: ${message.messageId}', name: 'NotificationService');
    }
  }
}