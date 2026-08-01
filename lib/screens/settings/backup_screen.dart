import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/inventory_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/backup_codec.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  Future<void> _saveAsFile(BuildContext context, String json) async {
    final bytes = Uint8List.fromList(utf8.encode(json));
    final file = XFile.fromData(
      bytes,
      name: 'flexinventory_backup.json',
      mimeType: 'application/json',
    );
    await Share.shareXFiles([file], subject: 'FlexInventory backup');
  }

  @override
  Widget build(BuildContext context) {
    final store = InventoryStore.instance;
    final json = BackupCodec.encode(
      items: store.items,
      transactions: store.transactions,
      categoryOrder: store.categoryOrder,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: json));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup copied to clipboard')),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Save a backup file to this device, or share it directly to another device.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _saveAsFile(context, json),
              icon: const Icon(Icons.save_alt),
              label: const Text('Save backup file'),
            ),
            const SizedBox(height: 20),
            Text(
              'Backup content',
              style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    json,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.textPrimary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
