import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const _firebaseSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
const _firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

@pragma('vm:entry-point')
Future<void> vyFirebaseBackgroundHandler(RemoteMessage message) async {
  if (!VyPushNotifications.isConfigured) return;
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: VyPushNotifications.firebaseOptions);
  }
}

class VyPushNotifications {
  VyPushNotifications._();

  static const channelId = 'vahedyab_updates';
  static const channelName = 'اعلان‌های واحد‌یاب';
  static const channelDescription = 'خبرها، وضعیت آگهی‌ها و رویدادهای حساب کاربری';
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    channelId,
    channelName,
    description: channelDescription,
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  static StreamSubscription<String>? _tokenSubscription;
  static StreamSubscription<RemoteMessage>? _foregroundSubscription;
  static StreamSubscription<RemoteMessage>? _openedSubscription;
  static void Function(Map<String, dynamic> data)? _onTap;
  static bool _initialized = false;

  static bool get isConfigured =>
      _firebaseApiKey.isNotEmpty &&
      _firebaseAppId.isNotEmpty &&
      _firebaseSenderId.isNotEmpty &&
      _firebaseProjectId.isNotEmpty;

  static FirebaseOptions get firebaseOptions => const FirebaseOptions(
        apiKey: _firebaseApiKey,
        appId: _firebaseAppId,
        messagingSenderId: _firebaseSenderId,
        projectId: _firebaseProjectId,
      );

  static Future<bool> initialize({
    void Function(Map<String, dynamic> data)? onNotificationTap,
  }) async {
    _onTap = onNotificationTap;
    if (!isConfigured) return false;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: firebaseOptions);
    }
    if (_initialized) return true;

    FirebaseMessaging.onBackgroundMessage(vyFirebaseBackgroundHandler);
    const initialization = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _local.initialize(
      initialization,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        _onTap?.call(payload == null || payload.isEmpty
            ? <String, dynamic>{}
            : <String, dynamic>{'notification_id': payload});
      },
    );
    final android = _local.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(_channel);

    _foregroundSubscription ??= FirebaseMessaging.onMessage.listen(_showForeground);
    _openedSubscription ??= FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _onTap?.call(message.data),
    );
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      scheduleMicrotask(() => _onTap?.call(initial.data));
    }
    _initialized = true;
    return true;
  }

  static Future<bool> requestPermissionAndRegister() async {
    if (!isConfigured || Firebase.apps.isEmpty) return false;
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      return false;
    }
    await _registerCurrentToken();
    _tokenSubscription ??=
        FirebaseMessaging.instance.onTokenRefresh.listen(_registerToken);
    return true;
  }

  static Future<void> syncForCurrentUser() async {
    if (!isConfigured || Firebase.apps.isEmpty ||
        Supabase.instance.client.auth.currentUser == null) return;
    final settings =
        await FirebaseMessaging.instance.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      await _registerCurrentToken();
      _tokenSubscription ??=
          FirebaseMessaging.instance.onTokenRefresh.listen(_registerToken);
    }
  }

  static Future<void> unregisterCurrentDevice() async {
    if (!isConfigured || Firebase.apps.isEmpty) return;
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null || token.isEmpty) return;
    await Supabase.instance.client.functions.invoke(
      'mobile-push-devices',
      body: {'action': 'unregister', 'fcm_token': token},
    );
  }

  static Future<void> _registerCurrentToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null && token.isNotEmpty) await _registerToken(token);
  }

  static Future<void> _registerToken(String token) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || token.isEmpty) return;
    await Supabase.instance.client.functions.invoke(
      'mobile-push-devices',
      body: {
        'action': 'register',
        'fcm_token': token,
        'platform': 'android',
        'device_label': 'واحد‌یاب، اندروید',
      },
    );
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      notification.title ?? 'واحد‌یاب',
      notification.body ?? '',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: message.data['notification_id']?.toString(),
    );
  }

  static Future<bool> notificationsEnabled() async {
    if (!isConfigured || Firebase.apps.isEmpty) return false;
    final settings =
        await FirebaseMessaging.instance.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  static Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    _tokenSubscription = null;
    _foregroundSubscription = null;
    _openedSubscription = null;
  }
}
