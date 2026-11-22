import 'package:flutter/material.dart';

import '../model/account.dart';
import '../model/booking.dart';
import '../model/console.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../service/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_theme.dart';
import '../widgets/avatar.dart';
import '../widgets/picker_field.dart';
import '../widgets/pill_chip.dart';
import '../widgets/tag_chip.dart';

/// Admin: booking details. Edit PS, date, start, hours and controllers (the
/// price is calculated again), accept / reject, check in, delete.
class AdminBookingDetailsScreen extends StatefulWidget {
  const AdminBookingDetailsScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  State<AdminBookingDetailsScreen> createState() =>
      _AdminBookingDetailsScreenState();
}

class _AdminBookingDetailsScreenState extends State<AdminBookingDetailsScreen> {
  final cafe = Services.cafe;
  late String _consoleId;
  late DateTime _day;
  late int _startHour;
  late int _hours;
  late int _controllers;

  Booking? get _booking => cafe.findBooking(widget.bookingId);

  @override
  void initState() {
    super.initState();
    final b = _booking;
    if (b != null) {
      _consoleId = b.consoleId;
      _day = Fmt.dateOnly(b.start);
      _startHour = b.start.hour;
      _hours = b.hours;
      _controllers = b.controllers;
    }
  }

  /// Price shown to the admin: the saved price, or a new one with today's
  /// prices when PS, hours or controllers were changed.
  int _price(Booking b) {
    final c = cafe.consoleById(_consoleId);
    final changed = _consoleId != b.consoleId ||
        _hours != b.hours ||
        _controllers != b.controllers;
    if (!changed || c == null) return b.price;
    return cafe.quote(c, hours: _hours, controllers: _controllers, vip: b.vip);
  }

  Future<void> _pickConsole() async {
    final picked = await pickFromSheet<String>(
      context,
      title: 'PS ID',
      selected: _consoleId,
      options: [
        for (final c in cafe.consoles)
          PickOption('${c.id} · ${c.type.label}${c.isVip ? ' · VIP' : ''}', c.id),
      ],
    );
    if (picked != null) setState(() => _consoleId = picked);
  }

  Future<void> _pickDate() async {
    final today = Fmt.dateOnly(DateTime.now());
    final first = _day.isBefore(today) ? _day : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: first,
      lastDate: DateTime(today.year + 1, 12, 31),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickStart() async {
    final picked = await pickFromSheet<int>(
      context,
      title: 'Start time',
      selected: _startHour,
      options: [
        for (final h in cafe.slotHours) PickOption(Fmt.hour(h), h),
      ],
    );
    if (picked != null) {
      setState(() {
        _startHour = picked;
        final max = cafe.maxHoursFor(picked);
        if (_hours > max) _hours = max;
      });
    }
  }

  Future<void> _pickHours() async {
    final max = cafe.maxHoursFor(_startHour);
    final picked = await pickFromSheet<int>(
      context,
      title: 'Hours',
      selected: _hours,
      options: [for (var h = 1; h <= max; h++) PickOption('$h', h)],
    );
    if (picked != null) setState(() => _hours = picked);
  }

  Future<void> _save() async {
    try {
      await cafe.updateBooking(
        widget.bookingId,
        consoleId: _consoleId,
        start: CafeService.slot(_day, _startHour),
        hours: _hours,
        controllers: _controllers,
      );
      if (!mounted) return;
      showMessage(context, 'Booking saved.');
      Navigator.pop(context);
    } on CafeException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Delete this booking?',
      message: 'This removes #${widget.bookingId} for good.',
      confirmLabel: 'Delete',
    );
    if (!ok || !mounted) return;
    try {
      await cafe.deleteBooking(widget.bookingId);
      if (!mounted) return;
      Navigator.pop(context);
    } on CafeException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  Future<void> _act(Future<void> Function() action, String done) async {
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
    return ListenableBuilder(
      listenable: cafe,
      builder: (context, _) {
        final b = _booking;
        if (b == null) {
          return Scaffold(
            appBar: AppBar(backgroundColor: AppColors.ink),
            body: Center(
              child: Text('This booking no longer exists.', style: AppText.muted(14)),
            ),
          );
        }
        final name = cafe.customerName(b);
        final isPending = b.status == BookingStatus.pending;
        final canCheckIn = cafe.checkInProblem(b) == null;
        final running = b.checkedIn && b.status != BookingStatus.done;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: const Icon(Icons.arrow_back, size: 20),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text('#${b.id}', style: AppText.heading(26)),
                          ),
                          StatusChip(b.status),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppCard(
                        child: Row(
                          children: [
                            Avatar(Account.initialsOf(name), size: 48),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, style: AppText.body(16, w: FontWeight.w600)),
                                  Text(cafe.customerPhone(b), style: AppText.muted(13)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PickerField(
                              label: 'PS ID',
                              value: _consoleId,
                              onTap: _pickConsole,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PickerField(
                              label: 'Date',
                              value: Fmt.day(_day),
                              onTap: _pickDate,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: PickerField(
                              label: 'Start',
                              value: Fmt.time(CafeService.slot(_day, _startHour)),
                              onTap: _pickStart,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PickerField(
                              label: 'Hours',
                              value: '$_hours',
                              onTap: _pickHours,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Controllers', style: AppText.muted(13)),
                      const SizedBox(height: 6),
                      SegmentedTabs(
                        labels: const ['1', '2', '3', '4'],
                        index: _controllers - 1,
                        onChanged: (i) => setState(() => _controllers = i + 1),
                      ),
                      const SizedBox(height: 12),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('Price (auto)', style: AppText.muted(13)),
                                const Spacer(),
                                Text('${_price(b)} EGP',
                                    style: AppText.heading(18)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Double booking is blocked automatically.',
                                style: AppText.muted(13)),
                          ],
                        ),
                      ),
                      if (isPending || canCheckIn || running) ...[
                        const SizedBox(height: 16),
                        if (isPending)
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  'Accept',
                                  compact: true,
                                  onPressed: () => _act(
                                      () => cafe.accept(b.id), 'Booking accepted.'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppButton(
                                  'Reject',
                                  compact: true,
                                  kind: AppButtonKind.danger,
                                  onPressed: () => _act(
                                      () => cafe.reject(b.id), 'Booking rejected.'),
                                ),
                              ),
                            ],
                          ),
                        if (canCheckIn) ...[
                          if (isPending) const SizedBox(height: 10),
                          AppButton(
                            'Check in customer',
                            kind: AppButtonKind.secondary,
                            compact: true,
                            onPressed: () =>
                                _act(() => cafe.checkIn(b.id), 'Customer checked in.'),
                          ),
                        ],
                        if (running)
                          AppButton(
                            'Finish session now',
                            kind: AppButtonKind.secondary,
                            compact: true,
                            onPressed: () => _act(() => cafe.finishSession(b.id),
                                'Session finished. Hours added.'),
                          ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton('Delete',
                            kind: AppButtonKind.danger, onPressed: _delete),
                      ),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: AppButton('Save', onPressed: _save)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
