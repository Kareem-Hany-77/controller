import 'package:flutter/material.dart';

import '../model/console.dart';
import '../model/prices.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../service/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_theme.dart';
import '../widgets/stepper_control.dart';

/// Admin: PS4, PS5, extra controller and VIP (AC) prices, with a live example.
/// New prices apply to new bookings only.
class AdminPricesScreen extends StatefulWidget {
  const AdminPricesScreen({super.key});

  @override
  State<AdminPricesScreen> createState() => _AdminPricesScreenState();
}

class _AdminPricesScreenState extends State<AdminPricesScreen> {
  static const int _step = 5;
  /// What the admin typed. Until they change something, the live prices
  /// from Firebase are shown (so loading late can never overwrite them).
  Prices? _edited;

  Prices get _p => _edited ?? Services.cafe.prices;

  /// Same idea for the opening hours (24 hour clock, closing 24 = midnight).
  int? _openEdited;
  int? _closeEdited;
  int get _open => _openEdited ?? Services.cafe.openHour;
  int get _close => _closeEdited ?? Services.cafe.closeHour;

  Widget _hoursRow(
    String title,
    int hour,
    VoidCallback? onMinus,
    VoidCallback? onPlus,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: AppText.body(16, w: FontWeight.w600)),
            ),
            StepperControl(
              value: hour,
              text: Fmt.hour(hour),
              onMinus: onMinus,
              onPlus: onPlus,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, int value, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body(16, w: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('EGP per hour', style: AppText.muted(13)),
                ],
              ),
            ),
            StepperControl(
              value: value,
              onMinus: value >= _step ? () => onChanged(value - _step) : null,
              onPlus: () => onChanged(value + _step),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    try {
      await Services.cafe.savePrices(_p);
      if (_openEdited != null || _closeEdited != null) {
        await Services.cafe.saveHours(_open, _close);
      }
      if (!mounted) return;
      showMessage(context, 'Saved.');
    } on CafeException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.cafe,
      builder: (context, _) => _content(),
    );
  }

  Widget _content() {
    // Example from the idea file: PS5 + VIP + 2 controllers, 2 hours.
    final example = _p.priceFor(
      type: ConsoleType.ps5,
      controllers: 2,
      vip: true,
      hours: 2,
    );
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        children: [
          Text('Prices & hours', style: AppText.heading(28)),
          const SizedBox(height: 16),
          _row('PS4', _p.ps4, (v) => setState(() => _edited = _p.copyWith(ps4: v))),
          _row('PS5', _p.ps5, (v) => setState(() => _edited = _p.copyWith(ps5: v))),
          _row('Extra controller', _p.extraController,
              (v) => setState(() => _edited = _p.copyWith(extraController: v))),
          _row('VIP · AC extra', _p.vipExtra,
              (v) => setState(() => _edited = _p.copyWith(vipExtra: v))),
          AppCard(
            borderColor: AppColors.cyan,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Example', style: AppText.muted(13)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text('PS5 + VIP + 2 controllers, 2 h',
                          style: AppText.body(15, w: FontWeight.w600)),
                    ),
                    Text('$example EGP', style: AppText.heading(18)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Opening hours', style: AppText.heading(20)),
          const SizedBox(height: 4),
          Text('Customers can start a booking from opening until closing.',
              style: AppText.muted(13)),
          const SizedBox(height: 12),
          _hoursRow(
            'Opens',
            _open,
            _open > 0 ? () => setState(() => _openEdited = _open - 1) : null,
            _open < _close - 1 ? () => setState(() => _openEdited = _open + 1) : null,
          ),
          _hoursRow(
            'Closes',
            _close,
            _close > _open + 1 ? () => setState(() => _closeEdited = _close - 1) : null,
            _close < 24 ? () => setState(() => _closeEdited = _close + 1) : null,
          ),
          const SizedBox(height: 4),
          Text(
            'New prices and hours apply to new bookings only. Existing bookings stay as they are.',
            style: AppText.muted(13),
          ),
          const SizedBox(height: 14),
          AppButton('Save changes', onPressed: _save),
        ],
      ),
    );
  }
}
