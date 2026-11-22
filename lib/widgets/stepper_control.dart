import 'package:flutter/material.dart';

import 'app_theme.dart';

/// "−  2  +" control (hours, prices). A null callback disables that side.
class StepperControl extends StatelessWidget {
  const StepperControl({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.text,
  });

  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  /// Shown instead of the number (e.g. "4 PM").
  final String? text;

  Widget _button(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.card2,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 20,
          color: onTap == null ? AppColors.line : AppColors.offWhite,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(Icons.remove, onMinus),
        SizedBox(
          width: text == null ? 44 : 64,
          child: Text(
            text ?? '$value',
            textAlign: TextAlign.center,
            style: AppText.heading(18),
          ),
        ),
        _button(Icons.add, onPlus),
      ],
    );
  }
}
