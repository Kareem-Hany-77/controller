import 'package:flutter/material.dart';

import 'app_theme.dart';

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Ask "are you sure?" before delete, cancel and similar actions.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(title, style: AppText.heading(20)),
      content: Text(message, style: AppText.muted(14)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Back', style: AppText.body(14, w: FontWeight.w600, color: AppColors.muted)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel,
              style: AppText.body(14, w: FontWeight.w600, color: AppColors.magenta)),
        ),
      ],
    ),
  );
  return result ?? false;
}

class PickOption<T> {
  const PickOption(this.label, this.value);
  final String label;
  final T value;
}

/// Bottom sheet with a list of choices. Returns the chosen value (or null).
Future<T?> pickFromSheet<T>(
  BuildContext context, {
  required String title,
  required List<PickOption<T>> options,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          children: [
            Text(title, style: AppText.heading(20)),
            const SizedBox(height: 8),
            for (final o in options)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Navigator.pop(ctx, o.value),
                title: Text(
                  o.label,
                  style: AppText.body(
                    16,
                    w: FontWeight.w600,
                    color: o.value == selected ? AppColors.cyan : AppColors.offWhite,
                  ),
                ),
                trailing: o.value == selected
                    ? const Icon(Icons.check, color: AppColors.cyan)
                    : null,
              ),
          ],
        ),
      ),
    ),
  );
}
