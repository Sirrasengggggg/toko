import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const int flashSaleNotifId = 100;

  static const String _channelId = 'flashsale_channel';
  static const String _channelName = 'Flash Sale Notifications';
  static const String _channelDescription =
      'Notifikasi promo spesial Apipi Sentral';

  Future<void> init() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(initSettings);
    _initialized = true;

    debugPrint('[NotificationService] Initialized');
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (!status.isGranted) {
      final result = await Permission.notification.request();
      debugPrint('[NotificationService] notif perm result: $result');
    }
  }

  Future<void> showFlashSaleNow() async {
    await init();
    await _requestNotificationPermission();

    const androidDetail = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      color: Colors.black,
    );

    const detail = NotificationDetails(android: androidDetail);

    await _plugin.show(
      flashSaleNotifId,
      'Flash Sale Apipi Sentral Dimulai!',
      'Yuk cek promo spesial, batas waktu cuma 5 menit!',
      detail,
    );

    debugPrint('[NotificationService] Flash sale notification shown');
  }

  Future<void> showTest() async {
    await init();
    await _requestNotificationPermission();

    const androidDetail = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Tes notifikasi flash sale',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      color: Colors.black,
    );

    const detail = NotificationDetails(android: androidDetail);

    await _plugin.show(
      999,
      'Test Notifikasi!',
      'Kalau ini muncul, notifikasi kamu sudah berfungsi 👍',
      detail,
    );

    debugPrint('[NotificationService] Test notification shown');
  }

  Future<void> cancelFlashSale() async {
    await init();
    await _plugin.cancel(flashSaleNotifId);
    debugPrint('[NotificationService] Flash sale notification cancelled');
  }
}
