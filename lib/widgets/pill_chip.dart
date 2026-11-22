import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Filter chip: cyan when selected (All / PS5 / PS4 / VIP, days, Today ...).
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.cyan : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? AppColors.cyan : AppColors.line),
        ),
        child: Text(
          label,
          style: AppText.body(
            14,
            w: FontWeight.w600,
            color: selected ? AppColors.ink : AppColors.offWhite,
          ),
        ),
      ),
    );
  }
}

/// Segmented control: Login / Register, Upcoming / Past, controllers 1-4 ...
/// The selected part is magenta.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? AppColors.magenta : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    labels[i],
                    style: AppText.body(
                      15,
                      w: FontWeight.w600,
                      color: i == index ? AppColors.ink : AppColors.offWhite,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
