import 'package:flutter/material.dart';
import '../widgets/cross_platform_image.dart';
import '../models/item.dart';
import '../services/inventory_store.dart';
import '../services/app_settings.dart';
import '../services/app_image_picker.dart';
import '../theme/app_theme.dart';
import '../theme/app_icons.dart';
import '../utils/units.dart';
import '../utils/parsing.dart';
import '../utils/responsive.dart';
import '../widgets/suggest_field.dart';
import '../l10n/strings.dart';

class AddEditItemScreen extends StatefulWidget {
  final Item? existingItem;

  const AddEditItemScreen({super.key, this.existingItem});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _store = InventoryStore.instance;

  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _subcategoryController = TextEditingController();
  final _quantityController = TextEditingController();
  final _minQuantityController = TextEditingController();
  final _notesController = TextEditingController();
  final _priceController = TextEditingController();
  final _tagInputController = TextEditingController();
  final _attrNameController = TextEditingController();
  final _attrValueController = TextEditingController();

  static const _maxTags = 10;
  static const _maxAttributes = 10;

  String _unit = 'pcs';
  bool _customUnitMode = false;
  final _customUnitController = TextEditingController();

  List<String> _tags = [];
  Map<String, String> _attributes = {};
  int _iconIndex = 0;
  int _colorIndex = 0;
  bool _isFavorite = false;
  String? _imagePath;
  List<String> _noteImagePaths = [];

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    if (item != null) {
      _nameController.text = item.name;
      _categoryController.text = item.category ?? '';
      _subcategoryController.text = item.subcategory ?? '';
      _unit = item.unit;
      if (Units.find(_unit) == null) {
        _customUnitMode = true;
        _customUnitController.text = _unit;
      }
      _quantityController.text = _formatNum(item.quantity);
      _minQuantityController.text = _formatNum(item.minQuantity);
      _notesController.text = item.notes ?? '';
      if (item.lastUnitPrice != null) {
        _priceController.text = _formatNum(item.lastUnitPrice!);
      }
      _tags = List.of(item.tags);
      _attributes = Map.of(item.attributes);
      _iconIndex = item.iconIndex;
      _colorIndex = item.colorIndex;
      _isFavorite = item.isFavorite;
      _imagePath = item.imagePath;
      _noteImagePaths = List.of(item.noteImagePaths);
    } else {
      final defaultMin = AppSettings.instance.defaultMinQuantity;
      if (defaultMin > 0) {
        _minQuantityController.text = _formatNum(defaultMin);
      }
    }
  }

  String _formatNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _subcategoryController.dispose();
    _quantityController.dispose();
    _minQuantityController.dispose();
    _notesController.dispose();
    _priceController.dispose();
    _tagInputController.dispose();
    _attrNameController.dispose();
    _attrValueController.dispose();
    _customUnitController.dispose();
    super.dispose();
  }

  void _commitTagInput([String? raw]) {
    final tag = (raw ?? _tagInputController.text).trim();
    if (tag.isEmpty) return;
    if (_tags.contains(tag)) {
      _tagInputController.clear();
      return;
    }
    if (_tags.length >= _maxTags) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Up to 10 tags per item')));
      return;
    }
    setState(() {
      _tags.add(tag);
      _tagInputController.clear();
    });
  }

  void _removeTag(String tag) => setState(() => _tags.remove(tag));

  void _commitAttributeInput() {
    final name = _attrNameController.text.trim();
    final value = _attrValueController.text.trim();
    if (name.isEmpty || value.isEmpty) return;
    if (_attributes.length >= _maxAttributes && !_attributes.containsKey(name)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Up to 10 custom attributes per item')));
      return;
    }
    setState(() {
      _attributes[name] = value;
      _attrNameController.clear();
      _attrValueController.clear();
    });
  }

  void _removeAttribute(String key) => setState(() => _attributes.remove(key));

  Future<void> _pickItemPhoto() async {
    final path = await pickImageWithSourceSheet(context);
    if (path != null) setState(() => _imagePath = path);
  }

  void _removeItemPhoto() => setState(() => _imagePath = null);

  Future<void> _addNoteImage() async {
    if (_noteImagePaths.length >= 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Up to 6 images on notes')));
      return;
    }
    final path = await pickImageWithSourceSheet(context);
    if (path != null) setState(() => _noteImagePaths.add(path));
  }

  void _removeNoteImage(String path) => setState(() => _noteImagePaths.remove(path));

  Future<void> _pickUnit() async {
    final families = <UnitFamily, String>{
      UnitFamily.pieces: 'Pieces',
      UnitFamily.volume: 'Volume',
      UnitFamily.weight: 'Weight',
      UnitFamily.length: 'Length',
    };

    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              for (final family in families.keys) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Text(
                    families[family]!,
                    style:  TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                for (final u in Units.standard.where((u) => u.family == family))
                  ListTile(
                    title: Text(u.label, style:  TextStyle(color: AppColors.textPrimary)),
                    trailing: _unit == u.code && !_customUnitMode
                        ? const Icon(Icons.check, color: AppColors.accentSecondary)
                        : null,
                    onTap: () => Navigator.pop(context, u.code),
                  ),
              ],
              const Divider(height: 24),
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: AppColors.accentSecondary),
                title: const Text('Custom unit...',
                    style: TextStyle(color: AppColors.accentSecondary, fontWeight: FontWeight.w600)),
                subtitle:  Text('e.g. box, roll, tube -- no auto-conversion',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                onTap: () => Navigator.pop(context, '__custom__'),
              ),
            ],
          ),
        );
      },
    );

    if (picked == null) return;
    if (picked == '__custom__') {
      setState(() => _customUnitMode = true);
    } else {
      setState(() {
        _customUnitMode = false;
        _unit = picked;
      });
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name is required')),
      );
      return;
    }

    if (_tagInputController.text.trim().isNotEmpty) _commitTagInput();
    if (_attrNameController.text.trim().isNotEmpty &&
        _attrValueController.text.trim().isNotEmpty) {
      _commitAttributeInput();
    }

    final resolvedUnit = _customUnitMode
        ? (_customUnitController.text.trim().isEmpty ? 'pcs' : _customUnitController.text.trim())
        : _unit;

    final item = Item(
      id: widget.existingItem?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      category: _categoryController.text.trim().isEmpty
          ? null
          : _categoryController.text.trim(),
      subcategory: _subcategoryController.text.trim().isEmpty
          ? null
          : _subcategoryController.text.trim(),
      tags: _tags,
      attributes: _attributes,
      unit: resolvedUnit,
      quantity: parseLocaleDouble(_quantityController.text) ?? 0,
      minQuantity: parseLocaleDouble(_minQuantityController.text) ?? 0,
      iconIndex: _iconIndex,
      colorIndex: _colorIndex,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      isFavorite: _isFavorite,
      lastUnitPrice: parseLocaleDouble(_priceController.text) ?? widget.existingItem?.lastUnitPrice,
      imagePath: _imagePath,
      noteImagePaths: _noteImagePaths,
      createdAt: widget.existingItem?.createdAt,
      updatedAt: DateTime.now(),
    );

    if (_isEditing) {
      _store.updateItem(item);
    } else {
      _store.addItem(item);
    }

    Navigator.pop(context);
  }

  void _delete() {
    if (widget.existingItem == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = _store.deleteItem(widget.existingItem!.id);
    Navigator.pop(context);
    if (removed != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('"${removed.name}" deleted'),
          action: SnackBarAction(
            label: Strings.undo,
            onPressed: () => _store.restoreItem(removed),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unitDef = _customUnitMode ? null : Units.find(_unit);
    final siblings = _customUnitMode ? <UnitDef>[] : Units.siblings(_unit);

    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(Strings.cancel),
        ),
        leadingWidth: 90,
        title: Text(_isEditing ? 'Edit Item' : 'New Item'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: _imagePath != null
                ? Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: buildFileImage(_imagePath!, width: 96, height: 96),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(onPressed: _pickItemPhoto, child: const Text('Change photo')),
                          TextButton(onPressed: _removeItemPhoto, child: const Text('Remove')),
                        ],
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _IconColorPicker(
                        iconIndex: _iconIndex,
                        colorIndex: _colorIndex,
                        onIconChanged: (i) => setState(() => _iconIndex = i),
                        onColorChanged: (i) => setState(() => _colorIndex = i),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _pickItemPhoto,
                        icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                        label: const Text('Use a photo instead'),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 24),

          const _SectionLabel('Name'),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(hintText: 'Item name'),
          ),
          const SizedBox(height: 20),

          const _SectionLabel('Category'),
          SuggestField(
            controller: _categoryController,
            hintText: 'Category',
            suggestionsBuilder: () => _store.allCategories,
          ),
          const SizedBox(height: 12),
          SuggestField(
            controller: _subcategoryController,
            hintText: 'Subcategory (optional)',
            suggestionsBuilder: () => _store.allSubcategories,
          ),
          const SizedBox(height: 20),

          const _SectionLabel('Current quantity'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    hintText: '0',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _customUnitMode
                    ? TextField(
                        controller: _customUnitController,
                        decoration: const InputDecoration(labelText: 'Custom unit'),
                      )
                    : InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _pickUnit,
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Unit'),
                          child: Text(unitDef?.label ?? _unit),
                        ),
                      ),
              ),
            ],
          ),
          if (_customUnitMode)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                   Icon(Icons.info_outline, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextButton(
                      onPressed: () => setState(() => _customUnitMode = false),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                      child: const Text('Choose from unit list instead',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            )
          else if (siblings.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Auto-converts with: ${siblings.map((u) => u.code).join(', ')}',
                style:  TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
          const SizedBox(height: 20),

          const _SectionLabel('Minimum quantity'),
           Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Text(
              'Below this, the item shows up on the Purchases tab',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          TextField(
            controller: _minQuantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Minimum quantity', hintText: '0'),
          ),
          const SizedBox(height: 20),

          _SectionLabel('Tags (${_tags.length}/$_maxTags)'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags
                .map((tag) => Chip(
                      label: Text(tag),
                      onDeleted: () => _removeTag(tag),
                      backgroundColor: AppColors.surfaceElevated,
                    ))
                .toList(),
          ),
          if (_tags.length < _maxTags) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagInputController,
                    decoration: const InputDecoration(hintText: 'Add tag'),
                    onSubmitted: _commitTagInput,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _commitTagInput(),
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(backgroundColor: AppColors.accentSecondary),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),

          _SectionLabel('Custom attributes (${_attributes.length}/$_maxAttributes)'),
          ..._attributes.entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${e.key}: ${e.value}',
                          style:  TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => _removeAttribute(e.key),
                      ),
                    ],
                  ),
                ),
              )),
          if (_attributes.length < _maxAttributes)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SuggestField(
                    controller: _attrNameController,
                    hintText: 'Attribute name',
                    suggestionsBuilder: () => _store.allAttributeNames,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SuggestField(
                    controller: _attrValueController,
                    hintText: 'Value',
                    suggestionsBuilder: () =>
                        _store.allAttributeValuesFor(_attrNameController.text),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filled(
                  onPressed: _commitAttributeInput,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(backgroundColor: AppColors.accentSecondary),
                ),
              ],
            ),
          const SizedBox(height: 20),

          const _SectionLabel('Purchase price (optional)'),
           Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Text(
              'Per unit. You can also set/update this later from Purchases → Add to stock.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          TextField(
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Price per unit (${AppSettings.instance.currency.symbol})',
              hintText: '0.00',
            ),
          ),
          const SizedBox(height: 20),

          const _SectionLabel('Notes'),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Optional notes'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 72,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final path in _noteImagePaths)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: buildFileImage(path, width: 72, height: 72),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: InkWell(
                            onTap: () => _removeNoteImage(path),
                            child: const CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, size: 12, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_noteImagePaths.length < 6)
                  InkWell(
                    onTap: _addNoteImage,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child:  Icon(Icons.add_photo_alternate_outlined, color: AppColors.textMuted),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SwitchListTile(
              title: const Text('Favorite'),
              subtitle:  Text(
                'Show in quick-select on the Log usage screen',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              value: _isFavorite,
              activeColor: AppColors.accentSecondary,
              onChanged: (v) => setState(() => _isFavorite = v),
            ),
          ),
          const SizedBox(height: 32),

          if (_isEditing)
            FilledButton(
              onPressed: _delete,
              style: FilledButton.styleFrom(backgroundColor: AppColors.statusEmpty),
              child: Text(Strings.deleteItem),
            ),
        ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style:  TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _IconColorPicker extends StatelessWidget {
  final int iconIndex;
  final int colorIndex;
  final ValueChanged<int> onIconChanged;
  final ValueChanged<int> onColorChanged;

  const _IconColorPicker({
    required this.iconIndex,
    required this.colorIndex,
    required this.onIconChanged,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppIcons.colorChoices[colorIndex];
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(AppIcons.all[iconIndex], color: color, size: 32),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppIcons.all.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final selected = i == iconIndex;
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onIconChanged(i),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? color.withValues(alpha: 0.25)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: selected ? Border.all(color: color, width: 1.5) : null,
                  ),
                  child: Icon(
                    AppIcons.all[i],
                    size: 18,
                    color: selected ? color : AppColors.textSecondary,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(AppIcons.colorChoices.length, (i) {
            final c = AppIcons.colorChoices[i];
            final selected = i == colorIndex;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: () => onColorChanged(i),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: selected ? Border.all(color: Colors.white, width: 2) : null,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
