import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/inventory_store.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import 'restock_sheet.dart';
import '../l10n/strings.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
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

  String _formatQty(double q) => q == q.roundToDouble() ? q.toInt().toString() : q.toString();

  @override
  Widget build(BuildContext context) {
    final lowStock = _store.lowStockItems;
    final currency = AppSettings.instance.currency.symbol;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: Text(Strings.navPurchases)),
      body: lowStock.isEmpty
          ?  Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nothing to buy right now.\nItems appear here once stock drops\nto or below their minimum quantity.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${Strings.needToBuy}: ${lowStock.length}',
                      style:  TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: lowStock.length,
                    itemBuilder: (context, index) {
                      final item = lowStock[index];
                      final descriptionParts = <String>[
                        if (item.category != null) item.category!,
                        if (item.tags.isNotEmpty) item.tags.join(', '),
                      ];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: item.status == StockStatus.empty
                                      ? AppColors.statusEmpty
                                      : AppColors.statusLow,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name,
                                      style:  TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Stock: ${_formatQty(item.quantity)} ${item.unit} · Min: ${_formatQty(item.minQuantity)} ${item.unit}',
                                    style:  TextStyle(
                                        fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                  if (descriptionParts.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        descriptionParts.join(' · '),
                                        style:  TextStyle(
                                            fontSize: 12, color: AppColors.textMuted),
                                      ),
                                    ),
                                  if (item.lastUnitPrice != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        'Last paid: $currency${item.lastUnitPrice!.toStringAsFixed(2)}/${item.unit}',
                                        style:  TextStyle(
                                            fontSize: 12, color: AppColors.textMuted),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () => showRestockSheet(context, item),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                              child: Text(Strings.addToStock, style: const TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
