import 'package:flutter/material.dart';

import '../model/booking.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../service/format.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_theme.dart';
import '../widgets/booking_tile.dart';
import '../widgets/pill_chip.dart';
import '../widgets/stat_tile.dart';
import '../widgets/tag_chip.dart';
import 'admin_booking_details_screen.dart';

enum _Filter { today, date, status }

/// Admin home: new booking badge, today's numbers, and the list of bookings
/// filtered by Today / Date / Status. New bookings can be accepted or rejected.
class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  _Filter _filter = _Filter.today;
  DateTime _date = DateTime.now();
  BookingStatus _status = BookingStatus.pending;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _filter = _Filter.date;
      });
    }
  }

  Future<void> _pickStatus() async {
    final picked = await pickFromSheet<BookingStatus>(
      context,
      title: 'Show bookings that are',
      selected: _status,
      options: [
        for (final s in BookingStatus.values) PickOption(s.label, s),
      ],
    );
    if (picked != null) {
      setState(() {
        _status = picked;
        _filter = _Filter.status;
      });
    }
  }

  List<Booking> _apply(List<Booking> all) {
    final now = DateTime.now();
    return switch (_filter) {
      _Filter.today => all.where((b) => Fmt.sameDay(b.start, now)).toList(),
      _Filter.date => all.where((b) => Fmt.sameDay(b.start, _date)).toList(),
      _Filter.status => all.where((b) => b.status == _status).toList(),
    };
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    try {
      await action();
      if (!mounted) return;
      showMessage(context, done);
    } on CafeException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cafe = Services.cafe;
    return ListenableBuilder(
      listenable: cafe,
      builder: (context, _) {
        final now = DateTime.now();
        final all = cafe.allBookings;
        final todays = all
            .where((b) =>
                Fmt.sameDay(b.start, now) && b.status != BookingStatus.cancelled)
            .toList();
        final todayHours = todays.fold<int>(0, (sum, b) => sum + b.hours);
        final newCount = cafe.newBookingsCount;
        final list = _apply(all);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(Fmt.day(now), style: AppText.muted(13)),
                        Text('Bookings', style: AppText.heading(30)),
                      ],
                    ),
                  ),
                  if (newCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Tag('$newCount new', color: AppColors.magenta),
                    ),
                  IconButton(
                    tooltip: 'Log out',
                    onPressed: Services.auth.logout,
                    icon: const Icon(Icons.logout, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'New',
                      value: '$newCount',
                      borderColor: AppColors.magenta,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: StatTile(label: 'Today', value: '${todays.length}')),
                  const SizedBox(width: 10),
                  Expanded(child: StatTile(label: 'Hours', value: '$todayHours')),
                ],
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    PillChip(
                      label: 'Today',
                      selected: _filter == _Filter.today,
                      onTap: () => setState(() => _filter = _Filter.today),
                    ),
                    const SizedBox(width: 10),
                    PillChip(
                      label: _filter == _Filter.date ? Fmt.day(_date) : 'Date',
                      selected: _filter == _Filter.date,
                      onTap: _pickDate,
                    ),
                    const SizedBox(width: 10),
                    PillChip(
                      label: _filter == _Filter.status ? _status.label : 'Status',
                      selected: _filter == _Filter.status,
                      onTap: _pickStatus,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text('No bookings here.', style: AppText.muted(14)),
                  ),
                ),
              for (final b in list) ...[
                AdminBookingTile(
                  booking: b,
                  customerName: cafe.customerName(b),
                  showDate: _filter != _Filter.today,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminBookingDetailsScreen(bookingId: b.id),
                    ),
                  ),
                  onAccept: () => _run(() => cafe.accept(b.id), 'Booking accepted.'),
                  onReject: () => _run(() => cafe.reject(b.id), 'Booking rejected.'),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}
