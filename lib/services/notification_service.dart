import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/item.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb || _initialized) return;
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(iOS: iosSettings, android: androidSettings),
    );
    _initialized = true;
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Future<void> notifyLowStock(Item item) async {
    if (kIsWeb || !_initialized) return;
    final isEmpty = item.quantity <= 0;
    await _plugin.show(
      item.id.hashCode,
      isEmpty ? '${item.name} is out of stock' : '${item.name} is running low',
      isEmpty
          ? 'Add it to your next order.'
          : '${_fmt(item.quantity)} ${item.unit} left, at or below your minimum of ${_fmt(item.minQuantity)} ${item.unit}.',
      const NotificationDetails(
        iOS: DarwinNotificationDetails(),
        android: AndroidNotificationDetails('low_stock', 'Low stock alerts'),
      ),
    );
  }
}

