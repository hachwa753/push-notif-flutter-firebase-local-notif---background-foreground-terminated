import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pushnotif/firebase_options.dart';
import 'package:pushnotif/home_page.dart';
import 'package:pushnotif/pages/detail_page.dart';
import 'package:pushnotif/services/firebase_notif_service.dart';

final navgatorKey = GlobalKey<NavigatorState>();
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final notifService = NotifService();
  await notifService.setUpLocalNotif();
  await notifService.initNotif();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navgatorKey,
      routes: {'/detail_page': (context) => DetailPage()},
      home: HomePage(),
    );
  }
}
