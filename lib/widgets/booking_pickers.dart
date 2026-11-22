import 'package:flutter/material.dart';

import '../service/format.dart';
import 'app_theme.dart';
import 'pill_chip.dart';

/// Row of day chips: Fri 6 · Sat 7 · Sun 8 ...
class DayChips extends StatelessWidget {
  const DayChips({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelect,
  });

  final List<DateTime> days;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final d in days) ...[
            PillChip(
              label: Fmt.dayShort(d),
              selected: Fmt.sameDay(d, selected),
              onTap: () => onSelect(d),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

/// Start time grid (3 columns). Busy or past times are crossed out.
class TimeSlotGrid extends StatelessWidget {
  const TimeSlotGrid({
    super.key,
    required this.hours,
    required this.selectedHour,
    required this.isEnabled,
    required this.onSelect,
  });

  final List<int> hours;
  final int? selectedHour;
  final bool Function(int hour) isEnabled;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 24) / 3;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final h in hours)
              SizedBox(
                width: width,
                height: 48,
                child: _slot(h),
              ),
          ],
        );
      },
    );
  }

  Widget _slot(int h) {
    final enabled = isEnabled(h);
    final selected = enabled && h == selectedHour;
    final Color fill = selected ? AppColors.cyan : Colors.transparent;
    final Color border = !enabled
        ? AppColors.line
        : AppColors.cyan;
    final Color text = selected
        ? AppColors.ink
        : enabled
            ? AppColors.cyan
            : AppColors.muted;
    return GestureDetector(
      onTap: enabled ? () => onSelect(h) : null,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Text(
          Fmt.hour(h),
          style: AppText.body(
            15,
            w: FontWeight.w600,
            color: text,
          ).copyWith(
            decoration: enabled ? TextDecoration.none : TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}
