import 'package:flutter/material.dart';
import 'quick_log_screen.dart';
import '../models/transaction.dart';
import '../services/inventory_store.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_card.dart';
import '../l10n/strings.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _store = InventoryStore.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() => setState(() {});

  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  String _dateLabel(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Future<void> _openQuickLog({StockTransaction? prefillFrom, StockTransaction? editingTransaction}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuickLogScreen(prefillFrom: prefillFrom, editingTransaction: editingTransaction),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transactions = _store.transactions;

    if (transactions.isEmpty) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(title: Text(Strings.navHistory)),
        body:  Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Logged usage will appear here.\nTry "Log usage" from the Home tab.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    final grouped = <String, List<StockTransaction>>{};
    for (final tx in transactions) {
      grouped.putIfAbsent(_dateKey(tx.date), () => []).add(tx);
    }

    return Scaffold(
        resizeToAvoidBottomInset: false,
      appBar: AppBar(title: Text(Strings.navHistory)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final group in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: Text(
                _dateLabel(group.value.first.date),
                style:  TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            for (final tx in group.value)
              TransactionCard(
                tx: tx,
                onRepeat: () => _openQuickLog(prefillFrom: tx),
                onEdit: () => _openQuickLog(editingTransaction: tx),
              ),
          ],
        ],
      ),
    );
  }
}
