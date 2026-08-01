import 'package:flutter/material.dart';
import '../../services/app_settings.dart';
import '../../utils/parsing.dart';
import '../../theme/app_theme.dart';

class LowStockDefaultScreen extends StatefulWidget {
  const LowStockDefaultScreen({super.key});

  @override
  State<LowStockDefaultScreen> createState() => _LowStockDefaultScreenState();
}

class _LowStockDefaultScreenState extends State<LowStockDefaultScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final v = AppSettings.instance.defaultMinQuantity;
    _controller = TextEditingController(text: v == 0 ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    AppSettings.instance.setDefaultMinQuantity(parseLocaleDouble(_controller.text) ?? 0);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Low stock threshold'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
              'Default minimum quantity for new items. You can still set a different value per item when creating or editing it.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Default minimum quantity', hintText: '0'),
            ),
          ],
        ),
      ),
    );
  }
}
