import 'package:flutter/material.dart';
import '../services/inventory_store.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

enum _Period { month, year, all }

class _UsageLine {
  final String itemName;
  double quantity;
  String unit;
  double cost;
  bool costIsPartial; // true if some of the quantity had no known price

  _UsageLine({required this.itemName, required this.quantity, required this.unit, required this.cost, required this.costIsPartial});
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  _Period _period = _Period.month;
  final _store = InventoryStore.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() {});

  (DateTime, DateTime) _range() {
    final now = DateTime.now();
    switch (_period) {
      case _Period.month:
        return (DateTime(now.year, now.month, 1), DateTime(now.year, now.month + 1, 1));
      case _Period.year:
        return (DateTime(now.year, 1, 1), DateTime(now.year + 1, 1, 1));
      case _Period.all:
        return (DateTime(2000), DateTime(now.year + 1));
    }
  }

  List<_UsageLine> _usageBreakdown() {
    final (start, end) = _range();
    final txs = _store.transactionsBetween(start, end);
    final byItem = <String, _UsageLine>{};
    final priceById = {for (final i in _store.items) i.id: i.lastUnitPrice};

    for (final tx in txs) {
      for (final e in tx.entries) {
        final price = priceById[e.itemId];
        final line = byItem.putIfAbsent(
          e.itemId,
          () => _UsageLine(itemName: e.itemName, quantity: 0, unit: e.unit, cost: 0, costIsPartial: false),
        );
        line.quantity += e.quantity;
        if (price != null) {
          line.cost += e.quantity * price;
        } else {
          line.costIsPartial = true;
        }
      }
    }
    final list = byItem.values.toList()..sort((a, b) => b.cost.compareTo(a.cost));
    return list;
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final currency = AppSettings.instance.currency.symbol;
    final (start, end) = _range();
    final txCount = _store.transactionsBetween(start, end).length;
    final usage = _usageBreakdown();
    final totalCost = usage.fold(0.0, (sum, l) => sum + l.cost);
    final hasPartial = usage.any((l) => l.costIsPartial);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ResponsiveBody(
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text('Current stock value',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 4),
                Text('$currency${_store.totalStockValue.toStringAsFixed(2)}',
                    style:  TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                if (_store.unpricedItemCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${_store.unpricedItemCount} item${_store.unpricedItemCount == 1 ? '' : 's'} have no recorded price, so their value isn\'t included',
                      style:  TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('This month'),
                  selected: _period == _Period.month,
                  onSelected: (_) => setState(() => _period = _Period.month),
                  selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('This year'),
                  selected: _period == _Period.year,
                  onSelected: (_) => setState(() => _period = _Period.year),
                  selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('All time'),
                  selected: _period == _Period.all,
                  onSelected: (_) => setState(() => _period = _Period.all),
                  selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _StatBox(label: 'Logs recorded', value: '$txCount'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  label: 'Estimated usage cost',
                  value: '$currency${totalCost.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
          if (hasPartial)
             Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Some used items have no recorded price, so this cost is a partial estimate.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
          const SizedBox(height: 20),

           Text('Used in this period',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          if (usage.isEmpty)
             Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Nothing logged in this period yet.',
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            ...usage.map((l) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l.itemName, style:  TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                      ),
                      Text('${_fmt(l.quantity)} ${l.unit}',
                          style:  TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(width: 10),
                      Text(
                        l.cost > 0 || !l.costIsPartial ? '$currency${l.cost.toStringAsFixed(2)}' : '—',
                        style:  TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                )),
        ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style:  TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style:  TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
