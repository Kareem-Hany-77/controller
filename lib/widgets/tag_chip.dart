import 'package:flutter/material.dart';

import '../model/booking.dart';
import 'app_theme.dart';

/// Small rounded label like "PS5", "VIP · AC" or "3 new".
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.color = AppColors.cyan});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tint(color, 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: AppText.body(11, w: FontWeight.w600, color: color)),
    );
  }
}

/// Pending (magenta), Confirmed (cyan), Done and Cancelled (muted).
/// [label] can replace the text, e.g. "New" for a pending booking.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.label});

  final BookingStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.pending => AppColors.magenta,
      BookingStatus.confirmed => AppColors.cyan,
      BookingStatus.done => AppColors.muted,
      BookingStatus.cancelled => AppColors.muted,
    };
    return Tag(label ?? status.label, color: color);
  }
}
