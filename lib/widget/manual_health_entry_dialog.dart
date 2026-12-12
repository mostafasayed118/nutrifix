import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/settings/manual_health_store.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// One measurement per dialog. A date change pre-fills that date's stored
/// value so the user can edit instead of re-entering from scratch.
class ManualHealthEntryDialog extends StatefulWidget {
  const ManualHealthEntryDialog({
    super.key,
    required this.isSteps,
    required this.store,
    required this.today,
  });

  final bool isSteps;
  final ManualHealthStore store;
  final DateTime today;

  @override
  State<ManualHealthEntryDialog> createState() =>
      _ManualHealthEntryDialogState();
}

class _ManualHealthEntryDialogState extends State<ManualHealthEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _valueController;
  late final TextEditingController _dateController;

  @override
  void initState() {
    super.initState();
    final stored = widget.isSteps
        ? widget.store.stepsFor(widget.today)
        : widget.store.heartRateFor(widget.today);
    _valueController = TextEditingController(
      text: stored?.toString() ?? '',
    );
    _dateController = TextEditingController(
      text: ManualHealthStore.dateKey(widget.today),
    );
  }

  @override
  void dispose() {
    _valueController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  DateTime? _parsedDate() => DateTime.tryParse(_dateController.text.trim());

  void _prefillForDate() {
    final date = _parsedDate();
    if (date == null) return;
    final stored = widget.isSteps
        ? widget.store.stepsFor(date)
        : widget.store.heartRateFor(date);
    _valueController.text = stored?.toString() ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final date = _parsedDate()!;
    final value = int.parse(_valueController.text.trim());
    if (widget.isSteps) {
      await widget.store.saveSteps(value, date);
    } else {
      await widget.store.saveHeartRate(value, date);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = widget.isSteps
        ? l10n.manualHealthEnterSteps
        : l10n.manualHealthEnterHeartRate;

    return AlertDialog(
      title: Text(title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('manualHealthValueField'),
              controller: _valueController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.manualHealthValue),
              validator: (raw) {
                final value = int.tryParse((raw ?? '').trim());
                if (value == null) {
                  return widget.isSteps
                      ? l10n.manualHealthInvalidSteps
                      : l10n.manualHealthInvalidHeartRate;
                }
                if (widget.isSteps && value < 0) {
                  return l10n.manualHealthInvalidSteps;
                }
                if (!widget.isSteps && (value < 30 || value > 250)) {
                  return l10n.manualHealthInvalidHeartRate;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('manualHealthDateField'),
              controller: _dateController,
              decoration: InputDecoration(labelText: l10n.manualHealthDate),
              onChanged: (_) => _prefillForDate(),
              validator: (raw) {
                final date = DateTime.tryParse((raw ?? '').trim());
                if (date == null) return l10n.manualHealthFutureDate;
                final today = DateTime(
                  widget.today.year,
                  widget.today.month,
                  widget.today.day,
                );
                if (DateTime(date.year, date.month, date.day).isAfter(today)) {
                  return l10n.manualHealthFutureDate;
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('manualHealthSave'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
