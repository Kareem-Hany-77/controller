import 'package:flutter/material.dart';

import 'app_card.dart';
import 'app_theme.dart';

/// Small number card: "38 h" Total played, "3" New, ...
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.borderColor,
  });

  final String label;
  final String value;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: borderColor,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.muted(13)),
          const SizedBox(height: 6),
          Text(value, style: AppText.heading(28)),
        ],
      ),
    );
  }
}
