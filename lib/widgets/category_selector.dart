import 'package:flutter/material.dart';
import 'package:vcard_generator/models/vcard_model.dart';

/// Category selector widget
class CategorySelector extends StatelessWidget {
  final VCardCategory selectedCategory;
  final ValueChanged<VCardCategory> onCategoryChanged;
  final bool showLabel;

  const CategorySelector({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            'Category',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: VCardCategory.values.map((category) {
            final isSelected = category == selectedCategory;
            return _CategoryChip(
              category: category,
              isSelected: isSelected,
              onTap: () => onCategoryChanged(category),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Category chip widget
class _CategoryChip extends StatelessWidget {
  final VCardCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? category.color : category.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? category.color
                : category.color.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 18,
              color: isSelected ? Colors.white : category.color,
            ),
            const SizedBox(width: 6),
            Text(
              category.label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: isSelected ? Colors.white : category.color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact category badge
class CategoryBadge extends StatelessWidget {
  final VCardCategory category;
  final double size;

  const CategoryBadge({super.key, required this.category, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size * 0.2),
      decoration: BoxDecoration(
        color: category.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: category.color.withOpacity(0.3), width: 1),
      ),
      child: Icon(category.icon, size: size * 0.6, color: category.color),
    );
  }
}
