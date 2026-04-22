import 'package:flutter/material.dart';
import 'package:okshort/core/theme/app_colors.dart';

class SortBar extends StatelessWidget {
  final int sortBy;
  final bool isAsc;
  final ValueChanged<int> onSort;

  const SortBar({
    super.key,
    required this.sortBy,
    required this.isAsc,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _SortChip(
            label: 'Mới nhất',
            value: 0,
            sortBy: sortBy,
            isAsc: isAsc,
            onTap: onSort,
          ),
          const SizedBox(width: 8),
          _SortChip(
            label: 'Xem nhiều',
            value: 2,
            sortBy: sortBy,
            isAsc: isAsc,
            onTap: onSort,
          ),
          const SizedBox(width: 8),
          _SortChip(
            label: 'Yêu thích',
            value: 3,
            sortBy: sortBy,
            isAsc: isAsc,
            onTap: onSort,
          ),
        ],
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final int value;
  final int sortBy;
  final bool isAsc;
  final ValueChanged<int> onTap;

  const _SortChip({
    required this.label,
    required this.value,
    required this.sortBy,
    required this.isAsc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = sortBy == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.black : Colors.white,
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 4),
              Icon(
                isAsc ? Icons.arrow_upward : Icons.arrow_downward,
                size: 12,
                color: Colors.black,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
