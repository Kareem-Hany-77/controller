import 'package:flutter/material.dart';

import '../model/console.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_theme.dart';
import '../widgets/console_editor_sheet.dart';
import '../widgets/tag_chip.dart';

/// Admin: all PlayStations. The switch shows or hides a PS for customers;
/// tap a card to edit or delete it; "Add PlayStation" adds a new one.
class AdminConsolesScreen extends StatelessWidget {
  const AdminConsolesScreen({super.key});

  String _subtitle(Console c) {
    if (!c.isActive) return 'Hidden from customers';
    return c.isVip ? 'VIP · AC' : 'Normal room';
  }

  @override
  Widget build(BuildContext context) {
    final cafe = Services.cafe;
    return SafeArea(
      child: ListenableBuilder(
        listenable: cafe,
        builder: (context, _) {
          final consoles = cafe.consoles;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              Row(
                children: [
                  Expanded(child: Text('Consoles', style: AppText.heading(28))),
                  Tag('${consoles.length} total'),
                ],
              ),
              const SizedBox(height: 16),
              for (final c in consoles) ...[
                AppCard(
                  onTap: () => ConsoleEditorSheet.show(context, console: c),
                  child: Opacity(
                    opacity: c.isActive ? 1 : 0.55,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c.id} · ${c.type.label}',
                                  style: AppText.body(16, w: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(_subtitle(c), style: AppText.muted(13)),
                            ],
                          ),
                        ),
                        Switch(
                          value: c.isActive,
                          onChanged: (v) async {
                            try {
                              await cafe.setConsoleActive(c.id, v);
                            } on CafeException catch (e) {
                              if (context.mounted) showMessage(context, e.message);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
              AppButton(
                'Add PlayStation',
                kind: AppButtonKind.secondary,
                onPressed: () => ConsoleEditorSheet.show(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
