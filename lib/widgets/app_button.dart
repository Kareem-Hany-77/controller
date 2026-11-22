// ignore_for_file: prefer_const_declarations

import 'package:flutter/material.dart';

import 'app_theme.dart';

enum AppButtonKind {
  /// Magenta fill: the main action.
  main,

  /// Cyan outline: secondary.
  secondary,

  /// Magenta outline: delete or reject.
  danger,
}

/// Height 52 and radius 14, as on the design sheet.
/// Use [compact] for buttons inside cards.
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    this.onPressed,
    this.kind = AppButtonKind.main,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
    );
    final textStyle = AppText.body(15, w: FontWeight.w600);
    final padding = const EdgeInsets.symmetric(horizontal: 16);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    final Widget button;
    if (kind == AppButtonKind.main) {
      button = ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.magenta,
          foregroundColor: AppColors.ink,
          disabledBackgroundColor: AppColors.line,
          disabledForegroundColor: AppColors.muted,
          elevation: 0,
          shape: shape,
          textStyle: textStyle,
          padding: padding,
        ),
        child: child,
      );
    } else {
      final color =
          kind == AppButtonKind.secondary ? AppColors.cyan : AppColors.magenta;
      button = OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          disabledForegroundColor: AppColors.muted,
          side: BorderSide(color: onPressed == null ? AppColors.line : color),
          shape: shape,
          textStyle: textStyle,
          padding: padding,
        ),
        child: child,
      );
    }
    return SizedBox(
      height: compact ? 42 : AppTheme.buttonHeight,
      child: button,
    );
  }
}
