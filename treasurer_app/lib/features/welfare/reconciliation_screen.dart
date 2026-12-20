import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../data/local/app_database.dart';

const _monthLabels = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Monthly welfare reconciliation: compares app-recorded paid totals with
/// cash/MoMo/other money actually counted by the treasurer.
class ReconciliationScreen extends StatefulWidget {
  const ReconciliationScreen({
    super.key,
    required this.database,
    required this.year,
    this.initialMonth,
  });

  final AppDatabase database;
  final int year;
  final int? initialMonth;

  @override
  State<ReconciliationScreen> createState() => _ReconciliationScreenState();
}

class _ReconciliationScreenState extends State<ReconciliationScreen> {
  final _cash = TextEditingController();
  final _momo = TextEditingController();
  final _other = TextEditingController();
  final _note = TextEditingController();

  late int _month;
  List<WelfarePayment> _payments = const [];
  WelfareReconciliation? _existing;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final fallback = widget.year == now.year ? now.month : 12;
    _month = (widget.initialMonth ?? fallback).clamp(1, 12);
    _load();
  }

  @override
  void dispose() {
    _cash.dispose();
    _momo.dispose();
    _other.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      widget.database.paymentsForYear(widget.year),
      widget.database.reconciliationForMonth(widget.year, _month),
    ]);
    if (!mounted) return;
    final payments = (results[0] as List<WelfarePayment>)
        .where((p) => p.month == _month)
        .toList();
    final existing = results[1] as WelfareReconciliation?;
    _payments = payments;
    _existing = existing;
    _cash.text = _fmt(existing?.countedCash ?? 0);
    _momo.text = _fmt(existing?.countedMomo ?? 0);
    _other.text = _fmt(existing?.countedOther ?? 0);
    _note.text = existing?.note ?? '';
    setState(() => _loading = false);
  }

  String _fmt(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);

  double _n(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0;

  List<WelfarePayment> get _paid =>
      _payments.where((p) => p.status == 'paid').toList();
  List<WelfarePayment> get _voided =>
      _payments.where((p) => p.status == 'voided').toList();

  double get _recorded => _paid.fold<double>(0, (sum, p) => sum + p.amount);
  double get _counted => _n(_cash) + _n(_momo) + _n(_other);
  double get _diff => _counted - _recorded;
  String get _label => _monthLabels[_month - 1];

  String? get _userId {
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.database.saveReconciliation(
        year: widget.year,
        month: _month,
        recordedTotal: _recorded,
        countedCash: _n(_cash),
        countedMomo: _n(_momo),
        countedOther: _n(_other),
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        reconciledBy: _userId,
        status: 'reconciled',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('$_label ${widget.year} reconciliation saved.')),
        );
      await _load();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final diff = _diff;
    final balanced = diff.abs() < 0.01;
    final color = balanced
        ? GmpcColors.success
        : (diff > 0 ? GmpcColors.primary : GmpcColors.error);
    final diffText = balanced
        ? 'Balanced'
        : (diff > 0
              ? '+${formatMoney(diff)} (over)'
              : '${formatMoney(diff)} (short)');

    return Scaffold(
      backgroundColor: GmpcColors.surface,
      appBar: AppBar(title: const Text('Reconciliation'), centerTitle: true),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(GmpcSizes.pagePadding),
                children: [
                  _card(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welfare month',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          initialValue: _month,
                          decoration: const InputDecoration(labelText: 'Month'),
                          items: [
                            for (var m = 1; m <= 12; m++)
                              DropdownMenuItem(
                                value: m,
                                child: Text('${_monthLabels[m - 1]} ${widget.year}'),
                              ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _month = value);
                            _load();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _card(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'System record',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _row('Paid payments', '${_paid.length}'),
                        _row('Voided payments', '${_voided.length}'),
                        const Divider(height: 20),
                        _row('Recorded total', formatMoney(_recorded), bold: true),
                        const SizedBox(height: 6),
                        const Text(
                          'Recorded total includes paid payments only. Voided payments are excluded.',
                          style: TextStyle(
                            color: GmpcColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _card(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Money counted',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _field(_cash, 'Cash counted (GH₵)'),
                        const SizedBox(height: 10),
                        _field(_momo, 'MoMo counted (GH₵)'),
                        const SizedBox(height: 10),
                        _field(_other, 'Other / bank (GH₵)'),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _note,
                          maxLines: 2,
                          textInputAction: TextInputAction.newline,
                          decoration: const InputDecoration(
                            labelText: 'Note (optional)',
                            hintText: 'Explain any difference',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _card(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _row('Counted total', formatMoney(_counted), bold: true),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Difference',
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                            Text(
                              diffText,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _existing == null
                              ? 'Not reconciled yet for this month.'
                              : 'Last saved: ${_fmtDate(_existing!.updatedAt)} (${_existing!.status})',
                          style: const TextStyle(
                            color: GmpcColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(_saving ? 'Saving...' : 'Save reconciliation'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Compare app records with money actually received/counted for the selected welfare month. Save after counting to keep a clear audit trail.',
                    style: TextStyle(color: GmpcColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GmpcColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GmpcColors.border),
      ),
      child: child,
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime value) {
    final d = value.toLocal();
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final ap = d.hour >= 12 ? 'PM' : 'AM';
    return '${d.day}/${d.month}/${d.year} $hour:$minute $ap';
  }
}
