import 'package:flutter/material.dart';
import '../../services/theme_service.dart';

class DifficultySelector extends StatelessWidget {
  final String selected;
  final List<Map<String, String>> options;
  final ValueChanged<String> onChanged;

  const DifficultySelector({
    super.key,
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options.map((option) {
        final value = option['value']!;
        final label = option['label']!;
        final desc = option['desc']!;
        final isSelected = selected == value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: option == options.last ? 0 : 8,
            ),
            child: _DifficultyChip(
              value: value,
              label: label,
              desc: desc,
              isSelected: isSelected,
              onTap: () => onChanged(value),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  final String value;
  final String label;
  final String desc;
  final bool isSelected;
  final VoidCallback onTap;

  const _DifficultyChip({
    required this.value,
    required this.label,
    required this.desc,
    required this.isSelected,
    required this.onTap,
  });

  Color _accentColor(String value) {
    switch (value) {
      case 'easy':
        return AppTheme.successGreen;
      case 'medium':
        return AppTheme.warningOrange;
      case 'hard':
        return AppTheme.errorRed;
      default:
        return AppTheme.primaryGold;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = _accentColor(value);
    final borderColor = isSelected
        ? accent
        : (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator);
    final bgColor = isSelected
        ? accent.withValues(alpha: 0.15)
        : (isDark ? AppTheme.darkSurface : AppTheme.lightSurface);
    final textPrimary = isDark
        ? AppTheme.darkTextPrimary
        : AppTheme.lightTextPrimary;
    final textSecondary = isDark
        ? AppTheme.darkTextSecondary
        : AppTheme.lightTextSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? accent : textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: textSecondary,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
