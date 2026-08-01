import 'package:flutter/material.dart';
import '../../services/app_settings.dart';
import '../../theme/app_theme.dart';

class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  final _settings = AppSettings.instance;

  static const _options = [
    (ThemeMode.system, 'System', 'Follows your device setting'),
    (ThemeMode.light, 'Light', ''),
    (ThemeMode.dark, 'Dark', ''),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView.separated(
        itemCount: _options.length,
        separatorBuilder: (_, __) =>  Divider(height: 1, color: AppColors.divider),
        itemBuilder: (context, i) {
          final (mode, label, subtitle) = _options[i];
          final selected = _settings.themeMode == mode;
          return ListTile(
            title: Text(label),
            subtitle: subtitle.isEmpty ? null : Text(subtitle, style: const TextStyle(fontSize: 12)),
            trailing: selected ? const Icon(Icons.check, color: AppColors.accentSecondary) : null,
            onTap: () => setState(() => _settings.setThemeMode(mode)),
          );
        },
      ),
    );
  }
}
