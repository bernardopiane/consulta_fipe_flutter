import 'package:flutter/material.dart';

import '../../../../../data/models/fipe_response_item.dart';

class FipeDropdown extends StatefulWidget {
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
  State<FipeDropdown> createState() => _FipeDropdownState();
}

class _FipeDropdownState extends State<FipeDropdown> {
  final TextEditingController _searchController = TextEditingController();
  List<FipeResponseItem> _filteredItems = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearchSheet() {
    if (!widget.enabled || widget.items.isEmpty) return;

    _filteredItems = List.from(widget.items);
    _searchController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDragHandle(context),
                  _buildSearchField(context, setSheetState),
                  if (_filteredItems.isEmpty)
                    _buildEmptyState(context)
                  else
                    _buildItemsList(context, setSheetState),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      _searchController.clear();
    });
  }

  Widget _buildDragHandle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildSearchField(
      BuildContext context, void Function(void Function()) setSheetState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Pesquisar ${widget.label.toLowerCase()}...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        onChanged: (query) {
          setSheetState(() {
            _filteredItems = widget.items
                .where((item) => item.nome
                    .toLowerCase()
                    .contains(query.toLowerCase()))
                .toList();
          });
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'Nenhum resultado encontrado',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildItemsList(
      BuildContext context, void Function(void Function()) setSheetState) {
    return Flexible(
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: _filteredItems.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey.shade200),
        itemBuilder: (context, index) {
          final item = _filteredItems[index];
          final isSelected = widget.selectedItem?.codigo == item.codigo;

          return ListTile(
            selected: isSelected,
            selectedTileColor:
                Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
            leading: Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade400,
              size: 20,
            ),
            title: Text(
              item.nome,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade900,
              ),
            ),
            onTap: () {
              widget.onChanged(item);
              Navigator.of(context).pop();
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      readOnly: true,
      onTap: widget.enabled && widget.items.isNotEmpty ? _openSearchSheet : null,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: Icon(
          widget.icon,
          color: widget.enabled ? theme.colorScheme.primary : Colors.grey,
        ),
        suffixIcon: Icon(
          widget.enabled ? Icons.keyboard_arrow_down : Icons.lock_outline,
          size: widget.enabled ? 24 : 18,
          color: widget.enabled ? Colors.grey.shade600 : Colors.grey,
        ),
        enabled: widget.enabled,
      ),
      controller: TextEditingController(
        text: widget.selectedItem?.nome ?? '',
      ),
      style: TextStyle(
        fontSize: 16,
        color: widget.selectedItem != null
            ? Colors.grey.shade900
            : Colors.grey.shade500,
      ),
    );
  }
}
