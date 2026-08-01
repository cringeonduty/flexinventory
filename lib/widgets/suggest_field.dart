import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SuggestField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final List<String> Function() suggestionsBuilder;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  const SuggestField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.suggestionsBuilder,
    this.onSubmitted,
    this.onChanged,
  });

  @override
  State<SuggestField> createState() => _SuggestFieldState();
}

class _SuggestFieldState extends State<SuggestField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      optionsBuilder: (textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        if (query.isEmpty) return const Iterable<String>.empty();
        return widget.suggestionsBuilder()
            .where((s) => s.toLowerCase().contains(query));
      },
      onSelected: (selection) => widget.onSubmitted?.call(selection),
      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        return TextField(
          controller: textController,
          focusNode: focusNode,
          onChanged: widget.onChanged,
          onSubmitted: (v) {
            onFieldSubmitted();
            widget.onSubmitted?.call(v);
          },
          decoration: InputDecoration(hintText: widget.hintText),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            color: AppColors.surface,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180, minWidth: 180),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return ListTile(
                    dense: true,
                    title: Text(option, style:  TextStyle(color: AppColors.textPrimary)),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
