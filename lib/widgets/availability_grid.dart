// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';

import '../model/console.dart';
import '../service/cafe_service.dart';
import '../service/format.dart';
import 'app_theme.dart';
import 'tag_chip.dart';

/// Busy day view: PS IDs down, hours across. Free = cyan, busy = magenta,
/// already started = dim. Tap a free hour to book it.
class AvailabilityGrid extends StatelessWidget {
  const AvailabilityGrid({
    super.key,
    required this.cafe,
    required this.consoles,
    required this.day,
    required this.onPickFree,
  });

  final CafeService cafe;
  final List<Console> consoles;
  final DateTime day;
  final void Function(Console console, int hour) onPickFree;

  @override
  Widget build(BuildContext context) {
    final hours = cafe.slotHours;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(width: 74),
            for (final h in hours)
              Expanded(
                child: Center(
                  child: Text(Fmt.hour(h), style: AppText.muted(11, w: FontWeight.w600)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final c in consoles)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 74,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.id, style: AppText.body(14, w: FontWeight.w600)),
                      Text(
                        c.isVip ? '${c.type.label} · VIP' : c.type.label,
                        style: AppText.muted(11),
                      ),
                    ],
                  ),
                ),
                for (final h in hours) Expanded(child: _cell(c, h)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: const [
            Tag('Free', color: AppColors.cyan),
            SizedBox(width: 8),
            Tag('Busy', color: AppColors.magenta),
            SizedBox(width: 8),
            Tag('Started', color: AppColors.muted),
          ],
        ),
      ],
    );
  }

  Widget _cell(Console c, int hour) {
    final start = CafeService.slot(day, hour);
    final past = CafeService.isPast(start);
    final free = cafe.isFree(c, start, 1);
    // The hour that is happening right now still shows as busy if booked.
    final ongoing = past &&
        !free &&
        DateTime.now().isBefore(start.add(const Duration(hours: 1)));
    final Color color = ongoing
        ? AppColors.magenta
        : past
            ? AppColors.muted
            : free
                ? AppColors.cyan
                : AppColors.magenta;
    final canTap = !past && free;
    return GestureDetector(
      onTap: canTap ? () => onPickFree(c, hour) : null,
      child: Container(
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: AppColors.tint(color, (past && !ongoing) ? 0.08 : 0.22),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: AppColors.tint(color, (past && !ongoing) ? 0.2 : 0.7)),
        ),
      ),
    );
  }
}
