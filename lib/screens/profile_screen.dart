import 'package:flutter/material.dart';

import '../model/booking.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../service/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_theme.dart';
import '../widgets/avatar.dart';
import '../widgets/booking_tile.dart';
import '../widgets/pill_chip.dart';
import '../widgets/stat_tile.dart';
import 'ticket_screen.dart';

/// "Me": profile, total hours, my bookings (Upcoming / Past), cancel, logout.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tab = 0; // 0 = Upcoming, 1 = Past

  Future<void> _editProfile() async {
    final me = Services.auth.current;
    if (me == null) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditProfileDialog(name: me.name),
    );
    if (saved == true && mounted) showMessage(context, 'Name saved.');
  }

  Future<void> _cancelNext(Booking next) async {
    final me = Services.auth.current;
    if (me == null) return;
    final ok = await confirmDialog(
      context,
      title: 'Cancel next booking?',
      message: '${next.consoleId} · ${Fmt.day(next.start)} · ${Fmt.hour(next.start.hour)} will be cancelled.',
      confirmLabel: 'Cancel booking',
    );
    if (!ok || !mounted) return;
    try {
      await Services.cafe.cancelBooking(next.id, userId: me.id);
      if (!mounted) return;
      showMessage(context, 'Booking cancelled.');
    } on CafeException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Services.auth;
    final cafe = Services.cafe;
    return ListenableBuilder(
      listenable: Listenable.merge([auth, cafe]),
      builder: (context, _) {
        final me = auth.current;
        if (me == null) return const SizedBox.shrink();
        final now = DateTime.now();
        final mine = cafe.bookingsOf(me.id); // only my own bookings
        final upcoming = mine.where((b) => b.isUpcoming(now)).toList();
        final past = mine.where((b) => !b.isUpcoming(now)).toList().reversed.toList();
        final list = _tab == 0 ? upcoming : past;
        final next = cafe.nextCancellable(me.id);
        final count = mine.where((b) => b.status != BookingStatus.cancelled).length;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              Row(
                children: [
                  Avatar(me.initials),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(me.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(17, w: FontWeight.w600)),
                        Text(me.phone, style: AppText.muted(13)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit name',
                    onPressed: _editProfile,
                    icon: const Icon(Icons.edit_outlined, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Total played',
                      value: '${cafe.hoursPlayed(me.id)} h',
                      borderColor: AppColors.cyan,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: StatTile(label: 'Bookings', value: '$count')),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedTabs(
                labels: const ['Upcoming', 'Past'],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      _tab == 0 ? 'No upcoming bookings.' : 'Nothing here yet.',
                      style: AppText.muted(14),
                    ),
                  ),
                ),
              for (final b in list) ...[
                UserBookingTile(
                  booking: b,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TicketScreen(bookingId: b.id),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
              AppButton(
                'Cancel next booking',
                kind: AppButtonKind.secondary,
                onPressed: next == null ? null : () => _cancelNext(next),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => auth.logout(),
                  child: Text('Log out',
                      style: AppText.body(14, w: FontWeight.w600, color: AppColors.muted)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.name});

  final String name;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.name);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await Services.auth.updateName(_name.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text('Edit name', style: AppText.heading(20)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(label: 'Name', controller: _name),
            const SizedBox(height: 10),
            Text('Your phone number is your login, so it cannot be changed.',
                style: AppText.muted(12)),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: AppText.body(13, color: AppColors.magenta)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Back', style: AppText.body(14, w: FontWeight.w600, color: AppColors.muted)),
        ),
        TextButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Saving...' : 'Save',
              style: AppText.body(14, w: FontWeight.w600, color: AppColors.magenta)),
        ),
      ],
    );
  }
}
