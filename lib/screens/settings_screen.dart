import 'package:flutter/material.dart';
import 'settings/language_screen.dart';
import 'settings/appearance_screen.dart';
import 'settings/currency_screen.dart';
import 'settings/low_stock_default_screen.dart';
import 'settings/notifications_screen.dart';
import 'settings/backup_screen.dart';
import 'settings/export_screen.dart';
import 'settings/import_screen.dart';
import 'settings/info_screen.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = AppSettings.instance;

  String _appearanceLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rows = <_SettingsRow>[
      _SettingsRow('Language', _settings.language.label, () => _open(const LanguageScreen())),
      _SettingsRow('Appearance', _appearanceLabel(_settings.themeMode), () => _open(const AppearanceScreen())),
      _SettingsRow('Units of measurement', null, () => _open(InfoScreen.units())),
      _SettingsRow('Currency', '${_settings.currency.code} (${_settings.currency.symbol})',
          () => _open(const CurrencyScreen())),
      _SettingsRow('Low stock threshold', null, () => _open(const LowStockDefaultScreen())),
      _SettingsRow('Notifications', _settings.lowStockNotificationsEnabled ? 'On' : 'Off',
          () => _open(const NotificationsScreen())),
      _SettingsRow('Backup', null, () => _open(const BackupScreen())),
      _SettingsRow('Import data', null, () => _open(const ImportScreen())),
      _SettingsRow('Export data', null, () => _open(const ExportScreen())),
      _SettingsRow('Help & support', null, () => _open(InfoScreen.help())),
      _SettingsRow('About', null, () => _open(InfoScreen.about())),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ResponsiveBody(
        child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: rows.length,
        separatorBuilder: (_, __) =>  Divider(height: 1, color: AppColors.divider),
        itemBuilder: (context, i) {
          final row = rows[i];
          return ListTile(
            title: Text(row.title, style:  TextStyle(color: AppColors.textPrimary)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (row.value != null)
                  Text(row.value!, style:  TextStyle(color: AppColors.textSecondary)),
                const SizedBox(width: 6),
                 Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
            onTap: row.onTap,
          );
        },
        ),
      ),
    );
  }
}

class _SettingsRow {
  final String title;
  final String? value;
  final VoidCallback onTap;
  _SettingsRow(this.title, this.value, this.onTap);
}
