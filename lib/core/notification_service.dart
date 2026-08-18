import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Handle background data messages here if needed.
}

class NotificationService {
  final FirebaseMessaging messaging;
  final FlutterLocalNotificationsPlugin local;

  NotificationService({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? local,
  }) : messaging = messaging ?? FirebaseMessaging.instance,
       local = local ?? FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    await local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    FirebaseMessaging.onMessage.listen(
      (message) => show(
        message.notification?.title ?? 'Task Manager',
        message.notification?.body ?? 'You have a task update.',
      ),
    );
  }

  Future<String?> token() => messaging.getToken();

  Future<void> show(String title, String body) => local.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title,
    body,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'task_updates',
        'Task updates',
        channelDescription: 'Task reminders and updates',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
  );

  Future<void> scheduleDueReminder({
    required int id,
    required String title,
    required DateTime dueDate,
  }) async {
    if (dueDate.isAfter(DateTime.now())) {
      await show('Upcoming task', title);
    }
  }
}
