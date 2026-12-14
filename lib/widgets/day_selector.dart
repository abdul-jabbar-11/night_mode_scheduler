import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/time_format.dart';

/// Row of seven day buttons (Mon … Sun). Works for single selection
/// (schedule screen) and multi selection (repeat days) via [isSelected].
class DaySelector extends StatelessWidget {
  const DaySelector({
    super.key,
    required this.isSelected,
    required this.onTap,
    this.showDates = false,
  });

  final bool Function(int weekday) isSelected;
  final ValueChanged<int> onTap;

  /// Shows the date number of the current week under each day name.
  final bool showDates;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      children: [
        for (var day = DateTime.monday; day <= DateTime.sunday; day++) ...[
          if (day > DateTime.monday) const SizedBox(width: 8),
          Expanded(
            child: _DayChip(
              label: weekdayShort[day - 1],
              date: showDates
                  ? DateTime(now.year, now.month, now.day - now.weekday + day)
                      .day
                  : null,
              selected: isSelected(day),
              onTap: () => onTap(day),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.date,
  });

  final String label;
  final int? date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = selected ? AppColors.background : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: weekdayNames[weekdayShort.indexOf(label)],
      child: Material(
        color: selected ? AppColors.lime : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? AppColors.lime : AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: date == null ? 48 : 62,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? textColor : AppColors.textSecondary,
                  ),
                ),
                if (date != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '$date',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
