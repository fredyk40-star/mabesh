import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../dashboard/dashboard_screen.dart';

/// One-time welfare year setup, shown only when the live year is unconfigured.
class WelfareSetupScreen extends StatefulWidget {
  const WelfareSetupScreen({
    super.key,
    required this.year,
    required this.database,
  });

  final int year;
  final AppDatabase database;

  @override
  State<WelfareSetupScreen> createState() => _WelfareSetupScreenState();
}

class _WelfareSetupScreenState extends State<WelfareSetupScreen> {
  final _monthlyController = TextEditingController(text: '20');
  final _dates = const LiveDateService();
  bool _carryOver = false;
  bool _saving = false;

  static const int monthsPerYear = 12;

  @override
  void dispose() {
    _monthlyController.dispose();
    super.dispose();
  }

  double get _monthlyAmount =>
      double.tryParse(_monthlyController.text.trim()) ?? 0;

  double get _annualTarget => _monthlyAmount * monthsPerYear;

  Future<void> _save() async {
    if (_monthlyAmount <= 0) {
      _showMessage('Enter a monthly amount greater than zero.');
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.database.saveSetting(
        WelfareSettingsCompanion.insert(
          year: Value(widget.year),
          monthlyAmount: _monthlyAmount,
          annualTarget: _annualTarget,
          carryOverUnpaid: Value(_carryOver),
          configuredAt: DateTime.now(),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            year: widget.year,
            database: widget.database,
          ),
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
      appBar: AppBar(title: const Text('Welfare Setup'), centerTitle: true),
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
              const Text('Monthly Amount (GH₵)', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              TextField(
                controller: _monthlyController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Annual Target (GH₵)', style: TextStyle(fontSize: 18)),
                    Text(
                      _annualTarget.toStringAsFixed(2),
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
              const SizedBox(height: 32),
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving ? 'Saving…' : 'Save & Open Dashboard',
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
