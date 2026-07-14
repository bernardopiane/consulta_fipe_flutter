import 'package:flutter/material.dart';

import '../../../../../data/models/fipe_response_item.dart';

class FipeDropdown extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final List<FipeResponseItem> items;
  final FipeResponseItem? selectedItem;
  final void Function(FipeResponseItem?) onChanged;
  final bool enabled;

  const FipeDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.items,
    required this.selectedItem,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DropdownButtonFormField<FipeResponseItem>(
      initialValue: selectedItem,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: enabled ? theme.colorScheme.primary : Colors.grey,
        ),
        enabled: enabled,
      ),
      items: enabled && items.isNotEmpty
          ? items
              .map((item) => DropdownMenuItem<FipeResponseItem>(
                    value: item,
                    child: Text(item.nome,
                        style: const TextStyle(fontSize: 14),
                        overflow: TextOverflow.ellipsis),
                  ))
              .toList()
          : null,
      onChanged: enabled ? onChanged : null,
      isExpanded: true,
      icon: enabled
          ? const Icon(Icons.keyboard_arrow_down)
          : const Icon(Icons.lock_outline, size: 18),
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(16),
    );
  }
}
