import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/inventory_store.dart';
import '../services/app_settings.dart';
import '../utils/parsing.dart';
import '../theme/app_theme.dart';

enum _RestockMode { pack, piece }

Future<void> showRestockSheet(BuildContext context, Item item) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _RestockSheet(item: item),
  );
}

class _RestockSheet extends StatefulWidget {
  final Item item;
  const _RestockSheet({required this.item});

  @override
  State<_RestockSheet> createState() => _RestockSheetState();
}

class _RestockSheetState extends State<_RestockSheet> {
  _RestockMode _mode = _RestockMode.pack;

  final _piecesPerPackController = TextEditingController();
  final _packsReceivedController = TextEditingController(text: '1');
  final _pricePerPackController = TextEditingController();

  final _quantityController = TextEditingController();
  final _pricePerUnitController = TextEditingController();

  @override
  void dispose() {
    _piecesPerPackController.dispose();
    _packsReceivedController.dispose();
    _pricePerPackController.dispose();
    _quantityController.dispose();
    _pricePerUnitController.dispose();
    super.dispose();
  }

  double? get _computedPricePerUnit {
    if (_mode == _RestockMode.piece) {
      return parseLocaleDouble(_pricePerUnitController.text);
    }
    final piecesPerPack = parseLocaleDouble(_piecesPerPackController.text);
    final pricePerPack = parseLocaleDouble(_pricePerPackController.text);
    if (piecesPerPack == null || piecesPerPack == 0 || pricePerPack == null) return null;
    return pricePerPack / piecesPerPack;
  }

  double? get _computedQuantityAdded {
    if (_mode == _RestockMode.piece) {
      return parseLocaleDouble(_quantityController.text);
    }
    final piecesPerPack = parseLocaleDouble(_piecesPerPackController.text);
    final packs = parseLocaleDouble(_packsReceivedController.text) ?? 1;
    if (piecesPerPack == null) return null;
    return piecesPerPack * packs;
  }

  void _submit() {
    final qty = _computedQuantityAdded;
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_mode == _RestockMode.pack
            ? 'Enter pieces per pack'
            : 'Enter quantity received')),
      );
      return;
    }
    if (_mode == _RestockMode.piece && _pricePerUnitController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the price per unit')),
      );
      return;
    }

    InventoryStore.instance.restock(widget.item.id, qty, _computedPricePerUnit);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${qty == qty.roundToDouble() ? qty.toInt() : qty} ${widget.item.unit} to stock')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = AppSettings.instance.currency.symbol;
    final pricePerUnit = _computedPricePerUnit;

    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add stock: ${widget.item.name}',
                style:  TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Received a pack/box'),
                    selected: _mode == _RestockMode.pack,
                    onSelected: (_) => setState(() => _mode = _RestockMode.pack),
                    selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Received pieces'),
                    selected: _mode == _RestockMode.piece,
                    onSelected: (_) => setState(() => _mode = _RestockMode.piece),
                    selectedColor: AppColors.accentSecondary.withValues(alpha: 0.2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_mode == _RestockMode.pack) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _piecesPerPackController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Pieces per pack (${widget.item.unit})',
                        hintText: '20',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _packsReceivedController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Packs received'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pricePerPackController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Price per pack ($currency)'),
                onChanged: (_) => setState(() {}),
              ),
            ] else ...[
              TextField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Quantity received (${widget.item.unit})'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pricePerUnitController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Price per unit ($currency) -- required'),
                onChanged: (_) => setState(() {}),
              ),
            ],
            if (pricePerUnit != null) ...[
              const SizedBox(height: 10),
              Text(
                'Price per unit: $currency${pricePerUnit.toStringAsFixed(2)}',
                style:  TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(backgroundColor: AppColors.accentSecondary),
              child: const Text('Add to stock'),
            ),
          ],
        ),
      ),
    );
  }
}
