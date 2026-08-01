import 'package:flutter/material.dart';
import '../../services/app_settings.dart';
import '../../theme/app_theme.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final _settings = AppSettings.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Currency')),
      body: ListView.separated(
        itemCount: AppSettings.currencies.length,
        separatorBuilder: (_, __) =>  Divider(height: 1, color: AppColors.divider),
        itemBuilder: (context, i) {
          final c = AppSettings.currencies[i];
          final selected = _settings.currency.code == c.code;
          return ListTile(
            title: Text('${c.code} (${c.symbol})'),
            trailing: selected ? const Icon(Icons.check, color: AppColors.accentSecondary) : null,
            onTap: () => setState(() => _settings.setCurrency(c)),
          );
        },
      ),
    );
  }
}
