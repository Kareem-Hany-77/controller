import 'package:flutter/material.dart';

import 'app_theme.dart';

/// A tappable field (label above, value inside) that opens a picker.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.muted(13)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(value,
                      overflow: TextOverflow.ellipsis, style: AppText.body(16)),
                ),
                const Icon(Icons.expand_more, color: AppColors.muted, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
