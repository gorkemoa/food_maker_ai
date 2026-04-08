import 'package:flutter/material.dart';
import '../../services/theme_service.dart';

/// Two horizontally-scrollable rows: one for beverages, one for foods.
/// Each chip shows an emoji + localised name and highlights when selected.
class ItemSelectorRows extends StatelessWidget {
  final List<Map<String, String>> beverageItems; // [{key, emoji, label}]
  final List<Map<String, String>> foodItems;
  final String beveragesLabel;
  final String foodsLabel;
  final String selectedKey;
  final ValueChanged<String> onSelect;

  const ItemSelectorRows({
    super.key,
    required this.beverageItems,
    required this.foodItems,
    required this.beveragesLabel,
    required this.foodsLabel,
    required this.selectedKey,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Beverages row ────────────────────────────────────────────────
        _SubLabel(label: beveragesLabel, color: subColor),
        const SizedBox(height: 8),
        _ItemRow(
          items: beverageItems,
          selectedKey: selectedKey,
          onSelect: onSelect,
        ),
        const SizedBox(height: 16),
        // ── Foods row ────────────────────────────────────────────────────
        _SubLabel(label: foodsLabel, color: subColor),
        const SizedBox(height: 8),
        _ItemRow(
          items: foodItems,
          selectedKey: selectedKey,
          onSelect: onSelect,
        ),
      ],
    );
  }
}

class _SubLabel extends StatelessWidget {
  final String label;
  final Color color;
  const _SubLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final List<Map<String, String>> items;
  final String selectedKey;
  final ValueChanged<String> onSelect;

  const _ItemRow({
    required this.items,
    required this.selectedKey,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i != 0) const SizedBox(width: 10),
            _ItemChip(
              emoji: items[i]['emoji']!,
              label: items[i]['label']!,
              itemKey: items[i]['key']!,
              isSelected: items[i]['key'] == selectedKey,
              onTap: () => onSelect(items[i]['key']!),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemChip extends StatelessWidget {
  final String emoji;
  final String label;
  final String itemKey;
  final bool isSelected;
  final VoidCallback onTap;

  const _ItemChip({
    required this.emoji,
    required this.label,
    required this.itemKey,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    final bgColor = isSelected
        ? primary.withValues(alpha: isDark ? 0.18 : 0.12)
        : (isDark ? AppTheme.darkSurface : AppTheme.lightSurface);
    final borderColor = isSelected
        ? primary
        : (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator);
    final labelColor = isSelected
        ? primary
        : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: labelColor,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
