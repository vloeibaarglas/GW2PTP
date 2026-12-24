/// Compact inventory filters: Type and Rarity dropdowns plus tri-state
/// Sellable and Bound segmented controls. Dense — matches the history
/// filter style.
library;

import 'package:material_ui/material_ui.dart';

import 'compact_group_by.dart';

/// Canonical GW2 rarity order for the dropdown (only values present in
/// the inventory are shown).
const List<String> rarityOrder = [
  'Junk',
  'Basic',
  'Fine',
  'Masterwork',
  'Rare',
  'Exotic',
  'Ascended',
  'Legendary',
];

String _triLabel(bool? v) => v == null ? 'All' : (v ? 'Yes' : 'No');

/// Human-readable label for a GW2 API item type: "UpgradeComponent" becomes
/// "Upgrade Component". Only the display label is changed — filtering still
/// uses the raw API value.
String humanizeItemType(String type) =>
    type.replaceAllMapped(RegExp(r'(?<=[a-z])(?=[A-Z])'), (_) => ' ');

class InventoryFilters extends StatelessWidget {
  final List<String> types;
  final List<String> rarities;
  final String? typeFilter;
  final String? rarityFilter;
  final bool? sellableFilter;
  final bool? boundFilter;
  final ValueChanged<String?> onTypeChanged;
  final ValueChanged<String?> onRarityChanged;
  final ValueChanged<bool?> onSellableChanged;
  final ValueChanged<bool?> onBoundChanged;

  const InventoryFilters({
    super.key,
    required this.types,
    required this.rarities,
    required this.typeFilter,
    required this.rarityFilter,
    required this.sellableFilter,
    required this.boundFilter,
    required this.onTypeChanged,
    required this.onRarityChanged,
    required this.onSellableChanged,
    required this.onBoundChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final caption = const TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.bold,
    );
    // Thin outline box so the dropdowns read as tappable selectors,
    // matching the search field's outlined look.
    Widget selectorBox(Widget child) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(10),
          ),
          child: child,
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: selectorBox(
                DropdownButton<String?>(
                  value: typeFilter,
                  isExpanded: true,
                  style: const TextStyle(fontSize: 14.5),
                  underline: const SizedBox.shrink(),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Type: All'),
                    ),
                    for (final t in types)
                      DropdownMenuItem<String?>(
                          value: t, child: Text(humanizeItemType(t))),
                  ],
                  onChanged: onTypeChanged,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: selectorBox(
                DropdownButton<String?>(
                  value: rarityFilter,
                  isExpanded: true,
                  style: const TextStyle(fontSize: 14.5),
                  underline: const SizedBox.shrink(),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Rarity: All'),
                    ),
                    for (final r in rarities)
                      DropdownMenuItem<String?>(value: r, child: Text(r)),
                  ],
                  onChanged: onRarityChanged,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sellable', style: caption),
                  const SizedBox(height: 5),
                  CompactGroupBy<bool?>(
                    values: const [null, true, false],
                    labelOf: _triLabel,
                    selected: sellableFilter,
                    onChanged: onSellableChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bound', style: caption),
                  const SizedBox(height: 5),
                  CompactGroupBy<bool?>(
                    values: const [null, true, false],
                    labelOf: _triLabel,
                    selected: boundFilter,
                    onChanged: onBoundChanged,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
