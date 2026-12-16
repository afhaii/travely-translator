import 'package:flutter/material.dart';

/// Keeps both icons outside the editable area, including on narrow screens.
class PhraseSearchField extends StatelessWidget {
  const PhraseSearchField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.onChanged,
    required this.hint,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textStyle = TextStyle(
      inherit: false,
      textBaseline: TextBaseline.alphabetic,
      color: colors.onSurface,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.35,
    );
    return Material(
      color: colors.surface,
      shape: StadiumBorder(side: BorderSide(color: colors.outline)),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(Icons.search_rounded, color: colors.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: fieldKey,
              controller: controller,
              onChanged: onChanged,
              style: textStyle,
              cursorColor: colors.onSurface,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: textStyle.copyWith(color: colors.onSurfaceVariant),
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) => value.text.isEmpty
                ? const SizedBox(width: 14)
                : IconButton(
                    tooltip: 'Clear search',
                    icon: Icon(Icons.clear, color: colors.onSurface),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
