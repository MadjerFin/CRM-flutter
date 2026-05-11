import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'api_service.dart';

class FirebaseService {
  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Permissão
    await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);

    // Notificações locais (para foreground)
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _localNotif.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: _onTap,
    );

    // Canal Android
    const channel = AndroidNotificationChannel(
      'wtc_channel', 'WTC Notificações',
      description: 'Mensagens e campanhas do WTC',
      importance: Importance.max,
    );
    await _localNotif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);

    // Foreground
    FirebaseMessaging.onMessage.listen(_showLocalNotification);

    // Background tap
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  static void _showLocalNotification(RemoteMessage msg) {
    final notif = msg.notification;
    if (notif == null) return;
    _localNotif.show(
      notif.hashCode,
      notif.title,
      notif.body,
      const NotificationDetails(
        android: AndroidNotificationDetails('wtc_channel', 'WTC Notificações',
            importance: Importance.max, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static void _handleMessage(RemoteMessage msg) {
    // Deeplink via dados do push
    final deeplink = msg.data['deeplink'];
    if (deeplink != null && deeplink.isNotEmpty) {
      // O go_router vai lidar com o deeplink
    }
  }

  static void _onTap(NotificationResponse response) {}

  static Future<void> registerTokenOnBackend() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    try {
      await ApiService.put('/auth/fcm-token', {'fcmToken': token});
    } catch (_) {}
  }
}
