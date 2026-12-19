import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../core/utils/money.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';
import '../shell/home_shell.dart';

/// Welfare year setup. Shown once after login when the live year is not
/// configured. Also opened from the dashboard gear icon in edit mode, with
/// the existing monthly amount and carry-over choice prefilled.
class WelfareSetupScreen extends StatefulWidget {
  const WelfareSetupScreen({
    super.key,
    required this.year,
    required this.database,
    this.existing,
  });

  final int year;
  final AppDatabase database;
  final WelfareSetting? existing;

  @override
  State<WelfareSetupScreen> createState() => _WelfareSetupScreenState();
}

class _WelfareSetupScreenState extends State<WelfareSetupScreen> {
  late final TextEditingController _monthlyController;
  final _dates = const LiveDateService();
  late bool _carryOver;
  late bool _registrationOpen;
  SmsSendMode _smsMode = SmsSendMode.app;
  bool _saving = false;
  final _smsPreference = SmsPreference();

  static const int monthsPerYear = 12;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final initial = existing?.monthlyAmount ?? 20;
    _monthlyController = TextEditingController(
      text: initial == initial.roundToDouble()
          ? initial.toStringAsFixed(0)
          : initial.toStringAsFixed(2),
    );
    _carryOver = existing?.carryOverUnpaid ?? false;
    _registrationOpen = existing?.registrationLinkActive ?? true;
    _smsPreference.getMode().then((value) {
      if (mounted) setState(() => _smsMode = value);
    });
  }

  @override
  void dispose() {
    _monthlyController.dispose();
    super.dispose();
  }

  double get _monthlyAmount =>
      double.tryParse(_monthlyController.text.trim()) ?? 0;

  double get _annualTarget => _monthlyAmount * monthsPerYear;

  Future<void> _save() async {
    if (widget.year > _dates.currentYear()) {
      _showMessage('Welfare year ${widget.year} has not started yet.');
      return;
    }
    if (_monthlyAmount <= 0) {
      _showMessage('Enter a monthly amount greater than zero.');
      return;
    }

    setState(() => _saving = true);
    try {
      final existing = widget.existing;
      await widget.database.saveSetting(
        WelfareSettingsCompanion.insert(
          year: Value(widget.year),
          monthlyAmount: _monthlyAmount,
          annualTarget: _annualTarget,
          carryOverUnpaid: Value(_carryOver),
          registrationLinkActive: Value(_registrationOpen),
          configuredAt: existing?.configuredAt ?? DateTime.now(),
        ),
      );
      await _smsPreference.setMode(_smsMode);
      if (!mounted) return;
      if (_isEdit) {
        _showMessage('Welfare settings saved.');
        Navigator.of(context).pop(true);
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              HomeShell(year: widget.year, database: widget.database),
        ),
      );
    } catch (_) {
      _showMessage('Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final now = _dates.now();

    return Scaffold(
      backgroundColor: GmpcColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Welfare Settings' : 'Welfare Setup'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(GmpcSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welfare year ${widget.year}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _dates.formatDateTime(now),
                style: const TextStyle(
                  fontSize: 16,
                  color: GmpcColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Monthly Amount (GH₵)',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _monthlyController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: GmpcSizes.gap),
              Container(
                padding: const EdgeInsets.all(GmpcSizes.gap),
                decoration: BoxDecoration(
                  color: GmpcColors.surface,
                  borderRadius: BorderRadius.circular(GmpcSizes.radius),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Annual target per member',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatMoney(_annualTarget),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: GmpcColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: GmpcSizes.gap),
              SwitchListTile.adaptive(
                value: _carryOver,
                onChanged: (value) => setState(() => _carryOver = value),
                title: const Text(
                  'Carry Over Unpaid Balance to Next Year',
                  style: TextStyle(fontSize: 16),
                ),
                contentPadding: EdgeInsets.zero,
              ),
              if (_isEdit) ...[
                const Divider(height: 32),
                SwitchListTile.adaptive(
                  value: _registrationOpen,
                  onChanged: (value) =>
                      setState(() => _registrationOpen = value),
                  title: const Text(
                    'Public Registration Link Open',
                    style: TextStyle(fontSize: 16),
                  ),
                  subtitle: const Text(
                    'Allow members to register from the web portal form.',
                    style: TextStyle(
                      fontSize: 14,
                      color: GmpcColors.textSecondary,
                    ),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: GmpcSizes.gap),
                Text(
                  'Changes to this switch go online on the next sync.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: GmpcColors.textSecondary,
                  ),
                ),
              ],
              const Divider(height: 32),
              const Text(
                'Receipts and Reminders by SMS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              const Text(
                "Auto-send uses this phone's SIM card. If there is no SIM/service/SMS permission or sending fails, the app will tell you.",
                style: TextStyle(fontSize: 14, color: GmpcColors.textSecondary),
              ),
              const SizedBox(height: 8),
              for (final mode in SmsSendMode.values)
                InkWell(
                  onTap: () => setState(() => _smsMode = mode),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            _smsMode == mode
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: _smsMode == mode
                                ? GmpcColors.primary
                                : GmpcColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mode.label,
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mode.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: GmpcColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving
                        ? 'Saving…'
                        : (_isEdit ? 'Save Changes' : 'Save & Open Dashboard'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
