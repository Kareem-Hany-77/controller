import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../model/booking.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import '../service/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_theme.dart';
import '../widgets/tag_chip.dart';

/// Admin: scan the booking QR when the customer arrives, see if it is valid,
/// and check the customer in. A booking ID can also be typed (no camera).
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required this.active});

  /// True while this tab is on screen (the camera only runs then).
  final bool active;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _manual = TextEditingController();
  String? _foundId;
  String? _notFound;
  String? _lastCode;

  @override
  void dispose() {
    _manual.dispose();
    super.dispose();
  }

  void _lookup(String code) {
    final b = Services.cafe.findByCode(code);
    setState(() {
      _foundId = b?.id;
      _notFound = b == null ? 'No booking found for "${code.trim()}".' : null;
    });
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value != _lastCode) {
        _lastCode = value;
        _lookup(value);
        break;
      }
    }
  }

  Future<void> _checkIn(Booking b) async {
    try {
      await Services.cafe.checkIn(b.id);
      if (!mounted) return;
      showMessage(context, 'Customer checked in.');
    } on CafeException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cafe = Services.cafe;
    return SafeArea(
      child: ListenableBuilder(
        listenable: cafe,
        builder: (context, _) {
          final found = _foundId == null ? null : cafe.findBooking(_foundId!);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              Text('Scan QR', style: AppText.heading(28)),
              const SizedBox(height: 16),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.cyan, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: widget.active
                      ? MobileScanner(onDetect: _onDetect)
                      : const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Or type the booking ID',
                      controller: _manual,
                      hint: 'B-1024',
                      onSubmitted: _lookup,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 90,
                    child: AppButton(
                      'Find',
                      kind: AppButtonKind.secondary,
                      onPressed: () => _lookup(_manual.text),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_notFound != null && found == null)
                AppCard(
                  borderColor: AppColors.magenta,
                  child: Text(_notFound!,
                      style: AppText.body(14, color: AppColors.magenta)),
                ),
              if (found != null) _result(cafe, found),
            ],
          );
        },
      ),
    );
  }

  Widget _result(CafeService cafe, Booking b) {
    final problem = cafe.checkInProblem(b);
    final valid = problem == null;
    return AppCard(
      borderColor: valid ? AppColors.cyan : AppColors.magenta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Tag(
                valid
                    ? 'Valid booking'
                    : b.checkedIn
                        ? 'Checked in'
                        : 'Not valid',
                color: valid ? AppColors.cyan : AppColors.magenta,
              ),
              const Spacer(),
              Text('#${b.id}', style: AppText.muted(13)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(cafe.customerName(b),
                    style: AppText.body(17, w: FontWeight.w600)),
              ),
              Text(b.consoleId, style: AppText.body(17, w: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${Fmt.day(b.start)}, ${Fmt.range(b.start, b.hours)} · ${b.controllers} controllers',
            style: AppText.muted(13),
          ),
          if (problem != null) ...[
            const SizedBox(height: 8),
            Text(problem, style: AppText.body(13, color: AppColors.magenta)),
          ],
          const SizedBox(height: 12),
          AppButton(
            'Check in customer',
            onPressed: valid ? () => _checkIn(b) : null,
          ),
        ],
      ),
    );
  }
}
