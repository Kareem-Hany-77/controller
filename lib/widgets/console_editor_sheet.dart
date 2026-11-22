import 'package:flutter/material.dart';

import '../model/console.dart';
import '../service/app_services.dart';
import '../service/cafe_service.dart';
import 'app_button.dart';
import 'app_feedback.dart';
import 'app_text_field.dart';
import 'app_theme.dart';
import 'pill_chip.dart';

/// Bottom sheet to add a PS or edit one (type, VIP) or delete it.
/// The PS ID cannot change after it is created, because bookings use it.
class ConsoleEditorSheet extends StatefulWidget {
  const ConsoleEditorSheet({super.key, this.console});

  /// Null means "Add PlayStation".
  final Console? console;

  static Future<void> show(BuildContext context, {Console? console}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => ConsoleEditorSheet(console: console),
    );
  }

  @override
  State<ConsoleEditorSheet> createState() => _ConsoleEditorSheetState();
}

class _ConsoleEditorSheetState extends State<ConsoleEditorSheet> {
  late final TextEditingController _id;
  late ConsoleType _type;
  late bool _vip;
  String? _error;

  bool get _isNew => widget.console == null;

  @override
  void initState() {
    super.initState();
    final c = widget.console;
    _id = TextEditingController(text: c?.id ?? _suggestId());
    _type = c?.type ?? ConsoleType.ps5;
    _vip = c?.isVip ?? false;
  }

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  String _suggestId() {
    var n = Services.cafe.consoles.length + 1;
    while (Services.cafe.consoleById('PS-${n.toString().padLeft(2, '0')}') != null) {
      n++;
    }
    return 'PS-${n.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    final id = _id.text.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '-');
    try {
      if (_isNew) {
        await Services.cafe.saveConsole(
          Console(id: id, type: _type, isVip: _vip),
          isNew: true,
        );
      } else {
        final c = widget.console!;
        c.type = _type;
        c.isVip = _vip;
        await Services.cafe.saveConsole(c, isNew: false);
      }
      if (!mounted) return;
      Navigator.pop(context);
    } on CafeException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _delete() async {
    final c = widget.console!;
    final ok = await confirmDialog(
      context,
      title: 'Delete ${c.id}?',
      message: 'The PlayStation is removed from the cafe. To only hide it from customers, use the switch instead.',
      confirmLabel: 'Delete',
    );
    if (!ok || !mounted) return;
    try {
      await Services.cafe.deleteConsole(c.id);
      if (!mounted) return;
      Navigator.pop(context);
    } on CafeException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_isNew ? 'Add PlayStation' : 'Edit ${widget.console!.id}',
                  style: AppText.heading(22)),
              const SizedBox(height: 16),
              AppTextField(label: 'PS ID', controller: _id, readOnly: !_isNew),
              const SizedBox(height: 14),
              Text('Type', style: AppText.muted(13)),
              const SizedBox(height: 6),
              SegmentedTabs(
                labels: const ['PS4', 'PS5'],
                index: _type == ConsoleType.ps5 ? 1 : 0,
                onChanged: (i) =>
                    setState(() => _type = i == 1 ? ConsoleType.ps5 : ConsoleType.ps4),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text('VIP room with AC', style: AppText.body(15, w: FontWeight.w600)),
                  ),
                  Switch(value: _vip, onChanged: (v) => setState(() => _vip = v)),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 4),
                Text(_error!, style: AppText.body(13, color: AppColors.magenta)),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!_isNew) ...[
                    Expanded(
                      child: AppButton('Delete', kind: AppButtonKind.danger, onPressed: _delete),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(child: AppButton('Save', onPressed: _save)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
