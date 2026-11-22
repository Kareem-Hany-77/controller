import 'package:flutter/material.dart';

import '../model/booking.dart';
import '../service/format.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_theme.dart';
import 'tag_chip.dart';

/// Customer list row: "PS-01 / Sat 7 Nov · 6 PM" + status.
class UserBookingTile extends StatelessWidget {
  const UserBookingTile({super.key, required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.consoleId,
                    style: AppText.body(16, w: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  '${Fmt.day(booking.start)} · ${Fmt.hour(booking.start.hour)}',
                  style: AppText.muted(13),
                ),
              ],
            ),
          ),
          StatusChip(booking.status),
        ],
      ),
    );
  }
}

/// Admin list row: customer, PS and time. New (pending) bookings are
/// highlighted and have Accept / Reject buttons.
class AdminBookingTile extends StatelessWidget {
  const AdminBookingTile({
    super.key,
    required this.booking,
    required this.customerName,
    required this.onTap,
    required this.onAccept,
    required this.onReject,
    this.showDate = false,
  });

  final Booking booking;
  final String customerName;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final isNew = booking.status == BookingStatus.pending;
    final when = Fmt.range(booking.start, booking.hours);
    final sub = showDate
        ? '${Fmt.day(booking.start)} · ${booking.consoleId} · $when'
        : '${booking.consoleId} · $when';
    return AppCard(
      onTap: onTap,
      borderColor: isNew ? AppColors.magenta : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  customerName,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(16, w: FontWeight.w600),
                ),
              ),
              StatusChip(booking.status, label: isNew ? 'New' : null),
            ],
          ),
          const SizedBox(height: 4),
          Text(sub, style: AppText.muted(13)),
          if (isNew) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: AppButton('Accept', onPressed: onAccept, compact: true)),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    'Reject',
                    onPressed: onReject,
                    kind: AppButtonKind.danger,
                    compact: true,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
