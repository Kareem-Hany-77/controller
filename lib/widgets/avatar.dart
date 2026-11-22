import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Magenta circle with the person's initials ("SA").
class Avatar extends StatelessWidget {
  const Avatar(this.initials, {super.key, this.size = 52});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.magenta,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: AppText.heading(size * 0.36, color: AppColors.ink),
      ),
    );
  }
}
