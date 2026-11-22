import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../model/booking.dart';
import '../service/format.dart';
import 'app_theme.dart';

/// The off-white ticket with the booking QR.
class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.booking});

  final Booking booking;

  static const _dark = AppColors.ink;
  static const _soft = Color(0xFF5B5E78);

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Text(label, style: AppText.body(13, color: _soft)),
            const Spacer(),
            Text(value, style: AppText.body(15, w: FontWeight.w600, color: _dark)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Booking #${booking.id}', style: AppText.body(13, color: _soft)),
          const SizedBox(height: 2),
          Row(
            children: [
              Text(booking.consoleId, style: AppText.heading(34, color: _dark)),
              const Spacer(),
              if (booking.vip)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _dark,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'VIP · AC',
                    style: AppText.body(11, w: FontWeight.w600, color: AppColors.cyan),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _dark, width: 2),
              ),
              child: QrImageView(
                data: booking.qrCode,
                size: 180,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text('Show this QR at the cafe',
                style: AppText.body(13, color: _soft)),
          ),
          const SizedBox(height: 16),
          const _DashedLine(),
          _row('Date', Fmt.day(booking.start)),
          _row('Time', Fmt.range(booking.start, booking.hours)),
          _row('Controllers', '${booking.controllers}'),
          _row('Price', '${booking.price} EGP'),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final count = (box.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(width: 4, height: 1.5, color: const Color(0xFFB8B5AD)),
          ),
        );
      },
    );
  }
}
