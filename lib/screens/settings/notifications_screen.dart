import 'package:flutter/material.dart';
import '../../services/app_settings.dart';
import '../../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _settings = AppSettings.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Low-stock alerts'),
            subtitle:  Text(
              'Show a badge on Purchases and Home when items drop below their minimum quantity',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            value: _settings.lowStockNotificationsEnabled,
            activeColor: AppColors.accentSecondary,
            onChanged: (v) => setState(() => _settings.setLowStockNotifications(v)),
          ),
        ],
      ),
    );
  }
}
