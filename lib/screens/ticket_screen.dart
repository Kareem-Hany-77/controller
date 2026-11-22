import 'package:flutter/material.dart';

import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_theme.dart';
import '../widgets/tag_chip.dart';
import '../widgets/ticket_card.dart';

/// "Your ticket": the booking details and its QR code.
class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _cancel(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Cancel this booking?',
      message: 'The time will be free for other customers.',
      confirmLabel: 'Cancel booking',
    );
    final me = Services.auth.current;
    if (!ok || me == null || !context.mounted) return;
    try {
      await Services.cafe.cancelBooking(bookingId, userId: me.id);
      if (!context.mounted) return;
      showMessage(context, 'Booking cancelled.');
    } on CafeException catch (e) {
      if (!context.mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cafe = Services.cafe;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cafe,
          builder: (context, _) {
            final b = cafe.findBooking(bookingId);
            if (b == null) {
              return Center(
                child: Text('This booking no longer exists.',
                    style: AppText.muted(14)),
              );
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Your ticket', style: AppText.heading(28)),
                      ),
                      StatusChip(b.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(child: TicketCard(booking: b)),
                  ),
                  const SizedBox(height: 12),
                  if (cafe.canCancel(b))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppButton(
                        'Cancel booking',
                        kind: AppButtonKind.danger,
                        onPressed: () => _cancel(context),
                      ),
                    ),
                  AppButton(
                    'Done',
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
