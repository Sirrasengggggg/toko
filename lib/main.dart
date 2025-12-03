import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'views/auth/login_page.dart';
import 'views/home/home_page.dart';
import 'services/session_service.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();

  await Hive.initFlutter();
  await Hive.openBox('users');
  await Hive.openBox('session');
  await Hive.openBox('riwayat');
  await Hive.openBox('reviews');
  await Hive.openBox('cart');

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  final sessionService = SessionService();
  final initialUsername = sessionService.getUsername();

  runApp(MyApp(initialUsername: initialUsername));
}

class MyApp extends StatelessWidget {
  final String? initialUsername;
  const MyApp({super.key, this.initialUsername});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DigiSentral',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: (initialUsername != null)
          ? HomePage(username: initialUsername!)
          : const LoginPage(),
    );
  }
}
