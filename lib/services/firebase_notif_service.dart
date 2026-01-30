import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pushnotif/main.dart';

class NotifService {
  final FirebaseMessaging messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  Future<void> initNotif() async {
    //request permission
    final settings = await messaging.requestPermission();
    log('${settings.authorizationStatus}');

    //get token
    final token = await messaging.getToken();

    if (token != null) {
      log("FCM Token: $token");
    }

    //This will Trigger when
    // the app is in the foreground (user is using it).
    FirebaseMessaging.onMessage.listen(handleMessage);
    // This will Trigger when
    //the app is opened from background by tapping a notification.
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);

    //checks if the app was
    // opened from a terminated
    // state (app was killed
    final initialMessage = await messaging.getInitialMessage();

    if (initialMessage != null) {
      //addPostFrameCallback delays
      //execution until after the first frame
      //is rendered, so the BuildContext
      // is ready.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        handleMessage(initialMessage);
      });
    }
  }

  //we get remote msz and extract title & mszsz
  void handleMessage(RemoteMessage? message) {
    if (message == null) return;
    //extract msz
    final data = message.data;

    final title = data['title'] ?? message.notification?.title ?? "No title";
    final messageText =
        data['message'] ?? message.notification?.body ?? "No Message";

    log("$title - $messageText");
    //show notif in foreground
    final notificationId = DateTime.now().millisecondsSinceEpoch;
    flutterLocalNotificationsPlugin.show(
      notificationId,
      title,
      messageText,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'default_channel',
          'Default',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
    //first define global navkey
    //navigate to page
    navgatorKey.currentState?.pushNamed(
      '/detail_page',
      arguments: {'title': title, 'message': messageText},
    );
  }

  Future<void> setUpLocalNotif() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );
    await flutterLocalNotificationsPlugin.initialize(settings);
  }
}
