import 'package:flutter/material.dart';
import '../../services/app_settings.dart';
import '../../theme/app_theme.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final _settings = AppSettings.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Language')),
      body: ListView.separated(
        itemCount: AppLanguage.values.length,
        separatorBuilder: (_, __) =>  Divider(height: 1, color: AppColors.divider),
        itemBuilder: (context, i) {
          final lang = AppLanguage.values[i];
          final selected = _settings.language == lang;
          return ListTile(
            title: Text(lang.label),
            trailing: selected ? const Icon(Icons.check, color: AppColors.accentSecondary) : null,
            onTap: () {
              setState(() => _settings.setLanguage(lang));
            },
          );
        },
      ),
    );
  }
}
