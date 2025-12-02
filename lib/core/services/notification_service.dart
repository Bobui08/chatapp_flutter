import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:chatapp_flutter/core/services/call_keep_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';

import 'package:chatapp_flutter/routing/router.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/providers/unread_count_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});

class NotificationService {
  final Ref _ref;
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();

  NotificationService(this._ref);

  Future<void> initialize() async {
    await _initializeLocalNotifications();

    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      debugPrint('User granted provisional permission');
    } else {
      debugPrint('User declined or has not accepted permission');
    }

    String? token = await _firebaseMessaging.getToken();
    debugPrint("FCM Token: $token");

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      debugPrint('Message data: ${message.data}');
      _handleForegroundMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('A new onMessageOpenedApp event was published!');
      _handleNotificationTap(message.data);
    });

    final RemoteMessage? initialMessage = await _firebaseMessaging
        .getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App launched from terminated state via notification');
      _handleNotificationTap(initialMessage.data);
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Local Notification tapped: ${response.payload}');
        if (response.payload != null) {
          router.pushNamed(
            'chat',
            extra: {
              'chatId': response.payload,
              'otherUser': UserModel(
                uid: 'unknown',
                name: 'Loading...',
                email: '',
                photoURL: '',
                isOnline: false,
                lastSeen: DateTime.now(),
              ),
            },
          );
        }
      },
    );

    const androidChannel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(androidChannel);
  }

  Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  void _handleForegroundMessage(RemoteMessage message) async {
    if (message.data['type'] == 'call') {
      debugPrint('Incoming call in foreground - Navigating to Call Screen');

      router.pushNamed(
        'call',
        extra: {
          'meetingId': message.data['meetingId'] ?? '',
          'userName': message.data['callerName'] ?? 'Unknown',
          'isVideoCall': message.data['isVideo'] == 'true',
        },
      );
      return;
    }

    if (message.data['type'] == 'message') {
      try {
        await _audioPlayer.play(
          AssetSource('sounds/message-notification-sound.mp3'),
        );
      } catch (e) {
        debugPrint('Error playing notification sound: $e');
      }

      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 200);
      }

      _ref.read(unreadCountProvider.notifier).state++;

      debugPrint('Message received in foreground - Sound/Vibrate triggered');
    }
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    if (data['type'] == 'message') {
      final chatId = data['chatId'];
      if (chatId != null) {
        router.pushNamed(
          'chat',
          extra: {
            'chatId': chatId,
            'otherUser': UserModel(
              uid: 'unknown',
              name: 'Loading...',
              email: '',
              photoURL: '',
              isOnline: false,
              lastSeen: DateTime.now(),
            ),
          },
        );
      }
    } else if (data['type'] == 'call') {
      router.pushNamed(
        'call',
        extra: {
          'meetingId': data['meetingId'] ?? '',
          'userName': data['callerName'] ?? 'Unknown',
          'isVideoCall': data['isVideo'] == 'true',
        },
      );
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }
}

Future<String> _downloadAndSaveFile(String url, String fileName) async {
  final Directory directory = await getApplicationDocumentsDirectory();
  final String filePath = '${directory.path}/$fileName';
  final http.Response response = await http.get(Uri.parse(url));
  final File file = File(filePath);
  await file.writeAsBytes(response.bodyBytes);
  return filePath;
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling a background message: ${message.messageId}");

  if (message.data['type'] == 'call') {
    CallKeepService.displayIncomingCall(
      callerName: message.data['callerName'] ?? 'Unknown',
      callerId: message.data['callerId'] ?? 'unknown',
      callerAvatar: message.data['callerAvatar'] ?? '',
      isVideoCall: message.data['isVideo'] == 'true',
      meetingId: message.data['meetingId'] ?? '',
    );
    return;
  }

  if (message.data['type'] == 'message' && message.notification == null) {
    final localNotifications = FlutterLocalNotificationsPlugin();

    final senderName = message.data['senderName'] ?? 'New Message';
    final messageContent = message.data['messageContent'] ?? 'Sent a message';
    final senderAvatar = message.data['senderAvatar'];

    Person person;
    String? largeIconPath;

    if (senderAvatar != null && senderAvatar.isNotEmpty) {
      try {
        largeIconPath = await _downloadAndSaveFile(
          senderAvatar,
          'largeIcon_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );

        person = Person(
          name: senderName,
          icon: BitmapFilePathAndroidIcon(largeIconPath),
        );
      } catch (e) {
        debugPrint('Error downloading avatar: $e');
        person = Person(name: senderName);
      }
    } else {
      person = Person(name: senderName);
    }

    final messagingStyle = MessagingStyleInformation(
      person,
      messages: [Message(messageContent, DateTime.now(), person)],
    );

    final androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      styleInformation: messagingStyle,
      largeIcon: largeIconPath != null
          ? FilePathAndroidBitmap(largeIconPath)
          : null,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      senderName,
      messageContent,
      details,
      payload: message.data['chatId'],
    );
  }
}
