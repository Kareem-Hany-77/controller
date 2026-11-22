import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/console.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_theme.dart';
import '../widgets/booking_pickers.dart';
import '../widgets/pill_chip.dart';
import '../widgets/stepper_control.dart';
import '../widgets/tag_chip.dart';
import 'ticket_screen.dart';

/// Book one PS by its ID: day, start time, hours, controllers, VIP.
/// The price is calculated live. Double booking is blocked.
class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.console,
    this.initialDay,
    this.initialHour,
  });

  final Console console;
  final DateTime? initialDay;
  final int? initialHour;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final cafe = Services.cafe;
  late final List<DateTime> _days;
  late DateTime _day;
  int? _startHour;
  int _hours = 1;
  int _controllers = 2;
  late bool _vip;
  bool _busy = false;

  Console get console => widget.console;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _days = [
      for (var i = 0; i < 7; i++)
        DateTime(today.year, today.month, today.day + i),
    ];
    _day = widget.initialDay ?? _days.first;
    _vip = console.isVip;
    final wanted = widget.initialHour;
    if (wanted != null && cafe.canStart(console, _day, wanted)) {
      _startHour = wanted;
    } else {
      _startHour = _firstFreeHour();
    }
    _hours = _startHour == null ? 1 : _bestHours(_startHour!, 2);
  }

  int? _firstFreeHour() {
    for (final h in cafe.slotHours) {
      if (cafe.canStart(console, _day, h)) return h;
    }
    return null;
  }

  /// The longest booking up to [wanted] hours that fits (opening hours and
  /// other bookings).
  int _bestHours(int startHour, int wanted) {
    var h = math.max(1, math.min(wanted, cafe.maxHoursFor(startHour)));
    final start = CafeService.slot(_day, startHour);
    while (h > 1 && !cafe.isFree(console, start, h)) {
      h--;
    }
    return h;
  }

  void _selectDay(DateTime d) => setState(() {
        _day = d;
        _startHour = _firstFreeHour();
        _hours = _startHour == null ? 1 : _bestHours(_startHour!, _hours);
      });

  void _selectStart(int h) => setState(() {
        _startHour = h;
        _hours = _bestHours(h, _hours);
      });

  bool get _canIncrease {
    final h = _startHour;
    if (h == null || _hours >= cafe.maxHoursFor(h)) return false;
    return cafe.isFree(console, CafeService.slot(_day, h), _hours + 1);
  }

  int get _price => cafe.quote(
        console,
        hours: _hours,
        controllers: _controllers,
        vip: _vip,
      );

  Future<void> _confirm() async {
    final h = _startHour;
    final me = Services.auth.current;
    if (h == null || me == null || _busy) return;
    setState(() => _busy = true);
    try {
      final booking = await cafe.createBooking(
        user: me,
        console: console,
        start: CafeService.slot(_day, h),
        hours: _hours,
        controllers: _controllers,
        vip: _vip,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => TicketScreen(bookingId: booking.id)),
      );
    } on CafeException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cafe,
      builder: (context, _) {
        final extra = cafe.prices.extraController;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    children: [
                      _header(),
                      const SizedBox(height: 20),
                      DayChips(days: _days, selected: _day, onSelect: _selectDay),
                      const SizedBox(height: 20),
                      Text('Start time', style: AppText.muted(13)),
                      const SizedBox(height: 10),
                      TimeSlotGrid(
                        hours: cafe.slotHours,
                        selectedHour: _startHour,
                        isEnabled: (h) => cafe.canStart(console, _day, h),
                        onSelect: _selectStart,
                      ),
                      if (_startHour == null) ...[
                        const SizedBox(height: 10),
                        Text('No free time left on this day. Try another day.',
                            style: AppText.body(13, color: AppColors.magenta)),
                      ],
                      const SizedBox(height: 20),
                      AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('Hours',
                                  style: AppText.body(16, w: FontWeight.w600)),
                            ),
                            StepperControl(
                              value: _hours,
                              onMinus: _hours > 1
                                  ? () => setState(() => _hours--)
                                  : null,
                              onPlus: _canIncrease
                                  ? () => setState(() => _hours++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text('Controllers',
                                      style: AppText.body(16, w: FontWeight.w600)),
                                ),
                                Text('+$extra EGP each extra',
                                    style: AppText.muted(12)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SegmentedTabs(
                              labels: const ['1', '2', '3', '4'],
                              index: _controllers - 1,
                              onChanged: (i) =>
                                  setState(() => _controllers = i + 1),
                            ),
                          ],
                        ),
                      ),
                      if (console.isVip) ...[
                        const SizedBox(height: 12),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          child: Row(
                            children: [
                              const Icon(Icons.ac_unit, color: AppColors.cyan),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'VIP room with AC  (+${cafe.prices.vipExtra} EGP / hour)',
                                  style: AppText.body(15, w: FontWeight.w600),
                                ),
                              ),
                              Switch(
                                value: _vip,
                                onChanged: (v) => setState(() => _vip = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Text(
                        'Pay at the cafe. The cafe confirms your booking.',
                        style: AppText.muted(12),
                      ),
                    ],
                  ),
                ),
                _footer(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header() => Row(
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
            child: Text('Book ${console.id}', style: AppText.heading(26)),
          ),
          if (console.isVip) const Tag('VIP · AC', color: AppColors.magenta),
          const SizedBox(width: 6),
          Tag(console.type.label),
        ],
      );

  Widget _footer() => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total · $_hours ${_hours == 1 ? 'hour' : 'hours'}',
                      style: AppText.muted(13)),
                  Text('$_price EGP', style: AppText.heading(28)),
                ],
              ),
            ),
            SizedBox(
              width: 130,
              child: AppButton(
                'Confirm',
                onPressed: (_startHour == null || _busy) ? null : _confirm,
              ),
            ),
          ],
        ),
      );
}
