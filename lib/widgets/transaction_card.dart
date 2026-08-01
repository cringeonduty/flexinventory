import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';

class TransactionCard extends StatelessWidget {
  final StockTransaction tx;
  final VoidCallback onRepeat;
  final VoidCallback onEdit;
  final bool showDate;

  const TransactionCard({
    super.key,
    required this.tx,
    required this.onRepeat,
    required this.onEdit,
    this.showDate = true,
  });

  String _formatQty(double q) => q == q.roundToDouble() ? q.toInt().toString() : q.toString();

  String _formatDateTime(DateTime d) {
    final now = DateTime.now();
    final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
    final time = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return isToday ? 'Today, $time' : '${d.day}.${d.month}.${d.year}, $time';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDate) ...[
            Text(_formatDateTime(tx.date),
                style:  TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
          ],
          if (tx.isEmptyLog)
             Text(Strings.nothingUsed, style: TextStyle(color: AppColors.textSecondary))
          else
            ...tx.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(e.itemName,
                            style:  TextStyle(color: AppColors.textPrimary)),
                      ),
                      Text('${_formatQty(e.quantity)} ${e.unit}',
                          style:  TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: onRepeat, child: Text(Strings.repeat)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(onPressed: onEdit, child: Text(Strings.edit)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
