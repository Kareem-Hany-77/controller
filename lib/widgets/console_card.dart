import 'package:flutter/material.dart';

import '../model/console.dart';
import '../service/format.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_theme.dart';
import 'tag_chip.dart';

/// A PS on the customer home screen: ID, tags, price per hour, free/busy, Book.
class ConsoleCard extends StatelessWidget {
  const ConsoleCard({
    super.key,
    required this.console,
    required this.rate,
    required this.busyUntil,
    required this.onBook,
    this.highlight = false,
  });

  final Console console;

  /// Price per hour (the VIP extra is already included for a VIP PS).
  final int rate;

  /// Null when the PS is free right now.
  final DateTime? busyUntil;
  final VoidCallback onBook;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final busy = busyUntil != null;
    final dot = busy ? AppColors.magenta : AppColors.cyan;
    return AppCard(
      borderColor: highlight ? AppColors.magenta : null,
      glow: highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(console.id, style: AppText.heading(26)),
              const Spacer(),
              if (console.isVip) ...[
                const Tag('VIP · AC', color: AppColors.magenta),
                const SizedBox(width: 6),
              ],
              Tag(console.type.label),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('$rate EGP / hour', style: AppText.muted(13)),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                busy ? 'Busy until ${Fmt.hour(busyUntil!.hour)}' : 'Free now',
                style: AppText.body(13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton('Book', onPressed: onBook, compact: true),
        ],
      ),
    );
  }
}
