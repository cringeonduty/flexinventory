import 'package:flutter/material.dart';
import 'quick_log_screen.dart';
import 'settings_screen.dart';
import 'purchases_screen.dart';
import 'analytics_screen.dart';
import '../models/transaction.dart';
import '../services/inventory_store.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_card.dart';
import '../l10n/strings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return Strings.goodMorning;
    if (hour < 18) return Strings.goodAfternoon;
    return Strings.goodEvening;
  }

  Future<void> _openQuickLog({StockTransaction? prefillFrom, StockTransaction? editingTransaction}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuickLogScreen(prefillFrom: prefillFrom, editingTransaction: editingTransaction),
      ),
    );
  }

  void _openAnalytics() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final recentTx = _store.transactions.take(3).toList();
    final lowStockCount =
        AppSettings.instance.lowStockNotificationsEnabled ? _store.lowStockItems.length : 0;
    final currency = AppSettings.instance.currency.symbol;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: _openAnalytics,
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PurchasesScreen()),
                ),
              ),
              if (lowStockCount > 0)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.statusEmpty,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _greeting,
            style:  TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
           Text(
            Strings.addRecentExpenses,
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: () => _openQuickLog(),
            icon: const Icon(Icons.edit_outlined),
            label: Text(Strings.logUsage),
          ),
          const SizedBox(height: 24),

          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _openAnalytics,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(Strings.stockValue,
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text('$currency${_store.totalStockValue.toStringAsFixed(2)}',
                            style:  TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 32, color: AppColors.divider),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(Strings.logsThisMonth,
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text(
                          '${_store.transactionsBetween(DateTime(DateTime.now().year, DateTime.now().month, 1), DateTime(DateTime.now().year, DateTime.now().month + 1, 1)).length}',
                          style:  TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                   Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          if (recentTx.isNotEmpty) ...[
             Text(Strings.recentActivity,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            for (final tx in recentTx)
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
