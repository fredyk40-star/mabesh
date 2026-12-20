import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/gmpc_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/services/live_date_service.dart';
import '../../data/services/messaging_service.dart';

const monthLabels = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Shared payment flows: record a month, void a month, send a receipt or a
/// reminder. Used by the Welfare tab and the member profile page.
class WelfareActions {
  WelfareActions({
    required this.database,
    required this.year,
    required this.monthlyAmount,
    required this.smsMode,
  });

  final AppDatabase database;
  final int year;
  final double monthlyAmount;
  final SmsSendMode smsMode;

  bool get smsEnabled => smsMode != SmsSendMode.off;
  bool get smsAuto => smsMode == SmsSendMode.auto;

  static const _uuid = Uuid();
  static final _messaging = MessagingService();

  static void message(BuildContext context, String text) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Months of [year] that are due but not paid for this member.
  static List<int> unpaidDueMonths(
    List<WelfarePayment> payments, {
    required int month,
  }) {
    final paid = payments
        .where((p) => p.status == 'paid')
        .map((p) => p.month)
        .toSet();
    return [
      for (var m = 1; m <= month; m++)
        if (!paid.contains(m)) m,
    ];
  }

  /// Records or voids one month. Returns true when the data changed.
  Future<bool> onMonthTap(
    BuildContext context, {
    required Member member,
    required int month,
    required WelfarePayment? payment,
  }) async {
    if (!member.isActive || member.status != 'active') {
      message(
        context,
        member.isActive
            ? 'Approve ${member.fullName} in Members before recording payments.'
            : '${member.fullName} is archived. Restore them before recording payments.',
      );
      return false;
    }
    if (payment != null && payment.status == 'paid') {
      final reason = await showDialog<String>(
        context: context,
        builder: (_) => VoidPaymentDialog(month: monthLabels[month - 1]),
      );
      if (reason == null || !context.mounted) return false;
      try {
        await database.voidPayment(
          paymentId: payment.id,
          reason: reason,
          idempotencyKey: _uuid.v4(),
        );
        if (context.mounted) {
          message(context, 'Payment voided and queued for sync.');
        }
        return true;
      } catch (_) {
        if (context.mounted) {
          message(context, 'Could not void the payment. Try again.');
        }
        return false;
      }
    }

    final input = await showDialog<PaymentInput>(
      context: context,
      builder: (_) => RecordPaymentDialog(
        memberName: member.fullName,
        month: monthLabels[month - 1],
        defaultAmount: monthlyAmount,
      ),
    );
    if (input == null || !context.mounted) return false;

    final now = DateTime.now();
    final isOtherMonth = year != now.year || month != now.month;
    if (isOtherMonth) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => NonCurrentMonthDialog(
          month: monthLabels[month - 1],
          year: year,
          amount: input.amount,
        ),
      );
      if (confirmed != true || !context.mounted) return false;
    }

    try {
      await database.recordPayment(
        memberId: member.id,
        year: year,
        month: month,
        amount: input.amount,
        note: input.note,
        idempotencyKey: _uuid.v4(),
      );
      final paidAt = DateTime.now();
      if (context.mounted) {
        message(
          context,
          'GH₵ ${input.amount.toStringAsFixed(2)} recorded for '
          '${monthLabels[month - 1]}.',
        );
        await showReceipt(
          context,
          member: member,
          month: month,
          amount: input.amount,
          note: input.note,
          paidAt: paidAt,
        );
      }
      return true;
    } catch (_) {
      if (context.mounted) {
        message(context, 'Could not record the payment. Try again.');
      }
      return false;
    }
  }

  Future<void> showReceipt(
    BuildContext context, {
    required Member member,
    required int month,
    required double amount,
    required DateTime paidAt,
    String? note,
  }) async {
    final code = member.memberCode ?? 'Pending ID';
    final text = MessagingService.receiptText(
      memberName: member.fullName,
      memberCode: code,
      monthLabel: monthLabels[month - 1],
      year: year,
      amount: amount,
      paidAt: paidAt,
      note: note,
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => ReceiptDialog(
        member: member,
        month: month,
        year: year,
        amount: amount,
        note: note,
        paidAt: paidAt,
        shareText: text,
        smsMode: smsMode,
        onShareSms: () => _share(context, member, text, whatsApp: false),
        onShareWhatsApp: () => _share(context, member, text, whatsApp: true),
      ),
    );
  }

  Future<void> sendReminder(
    BuildContext context, {
    required Member member,
    required List<WelfarePayment> payments,
    required int dueThrough,
  }) async {
    final unpaid = unpaidDueMonths(payments, month: dueThrough);
    if (unpaid.isEmpty) {
      message(context, '${member.fullName} has no arrears for $year.');
      return;
    }
    final phone = member.phone;
    if (phone == null || phone.trim().isEmpty) {
      message(context, 'Add a phone number for ${member.fullName} first.');
      return;
    }
    final text = MessagingService.reminderText(
      memberName: member.fullName,
      memberCode: member.memberCode ?? 'Pending ID',
      year: year,
      unpaidMonths: [for (final m in unpaid) monthLabels[m - 1]],
      totalDue: unpaid.length * monthlyAmount,
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GmpcSizes.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Send reminder',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: GmpcColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: GmpcColors.border),
                ),
                child: Text(text, style: const TextStyle(fontSize: 15)),
              ),
              const SizedBox(height: 16),
              if (smsEnabled) ...[
                SizedBox(
                  height: GmpcSizes.minTapHeight,
                  child: FilledButton.icon(
                    icon: Icon(smsAuto ? Icons.send_rounded : Icons.sms_outlined),
                    label: Text(smsAuto ? 'Send SMS (auto)' : 'Send by SMS'),
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      if (smsAuto) {
                        final result = await _messaging.sendSmsAuto(
                          phone: phone,
                          body: text,
                        );
                        if (!context.mounted) return;
                        if (result.ok) {
                          message(context, 'SMS sent to $phone.');
                        } else {
                          final open = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('SMS not sent'),
                              content: Text(result.reason ?? 'SMS could not be sent.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Close'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Open SMS app'),
                                ),
                              ],
                            ),
                          );
                          if (open == true) {
                            final opened = await _messaging.openSmsApp(
                              phone: phone,
                              body: text,
                            );
                            if (!opened && context.mounted) {
                              message(context, 'Could not open the SMS app.');
                            }
                          }
                        }
                      } else {
                        final ok = await _messaging.openSmsApp(
                          phone: phone,
                          body: text,
                        );
                        if (!ok && context.mounted) {
                          message(context, 'Could not open the SMS app.');
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
              SizedBox(
                height: GmpcSizes.minTapHeight,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Send by WhatsApp'),
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    final ok = await _messaging.sendWhatsApp(
                      phone: phone,
                      body: text,
                    );
                    if (!ok && context.mounted) {
                      message(context, 'Could not open WhatsApp.');
                    }
                  },
                ),
              ),
              if (!smsEnabled)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'SMS is turned off in Welfare Settings.',
                    style: TextStyle(
                      fontSize: 14,
                      color: GmpcColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens one sheet with every member in arrears so reminders can be sent
  /// one after another without leaving the sheet.
  Future<void> showBulkReminders(
    BuildContext context, {
    required List<Member> members,
    required Map<String, List<WelfarePayment>> paymentsByMember,
    required int dueThrough,
  }) async {
    final arrears = <(Member, List<int>)>[];
    for (final member in members) {
      final unpaid = unpaidDueMonths(
        paymentsByMember[member.id] ?? const [],
        month: dueThrough,
      );
      if (unpaid.isNotEmpty) arrears.add((member, unpaid));
    }
    if (arrears.isEmpty) {
      message(context, 'No member is in arrears for $year.');
      return;
    }
    arrears.sort((a, b) => b.$2.length.compareTo(a.$2.length));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Reminders (${arrears.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Members in arrears for $year, most unpaid first.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: GmpcColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: arrears.length,
                  itemBuilder: (itemContext, index) {
                    final (member, unpaid) = arrears[index];
                    final phone = (member.phone ?? '').trim();
                    final due = unpaid.length * monthlyAmount;
                    final text = MessagingService.reminderText(
                      memberName: member.fullName,
                      memberCode: member.memberCode ?? 'Pending ID',
                      year: year,
                      unpaidMonths: [
                        for (final m in unpaid) monthLabels[m - 1],
                      ],
                      totalDue: due,
                    );
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: GmpcColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: GmpcColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.fullName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${unpaid.length} unpaid  •  '
                                  'GH₵ ${due.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: GmpcColors.warning,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (phone.isNotEmpty && smsEnabled)
                            IconButton(
                              tooltip: smsAuto ? 'Auto-send SMS' : 'Send SMS',
                              onPressed: () async {
                                if (smsAuto) {
                                  final result = await _messaging.sendSmsAuto(
                                    phone: phone,
                                    body: text,
                                  );
                                  if (!sheetContext.mounted) return;
                                  message(
                                    sheetContext,
                                    result.ok
                                        ? 'SMS sent to ${member.fullName}.'
                                        : (result.reason ?? 'SMS could not be sent.'),
                                  );
                                } else {
                                  final ok = await _messaging.openSmsApp(
                                    phone: phone,
                                    body: text,
                                  );
                                  if (!ok && sheetContext.mounted) {
                                    message(
                                      sheetContext,
                                      'Could not open the SMS app.',
                                    );
                                  }
                                }
                              },
                              icon: Icon(
                                smsAuto ? Icons.send_rounded : Icons.sms_outlined,
                                color: GmpcColors.primary,
                              ),
                            ),
                          if (phone.isNotEmpty)
                            IconButton(
                              tooltip: 'Send WhatsApp',
                              onPressed: () async {
                                final ok = await _messaging.sendWhatsApp(
                                  phone: phone,
                                  body: text,
                                );
                                if (!ok && sheetContext.mounted) {
                                  message(
                                    sheetContext,
                                    'Could not open WhatsApp.',
                                  );
                                }
                              },
                              icon: const Icon(
                                Icons.chat_outlined,
                                color: GmpcColors.success,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _share(
    BuildContext context,
    Member member,
    String text, {
    required bool whatsApp,
  }) async {
    final phone = member.phone ?? '';
    if (phone.trim().isEmpty) {
      if (context.mounted) {
        message(context, 'Add a phone number for ${member.fullName}.');
      }
      return;
    }
    if (whatsApp) {
      final ok = await _messaging.sendWhatsApp(phone: phone, body: text);
      if (!ok && context.mounted) {
        message(context, 'Could not open WhatsApp.');
      }
      return;
    }

    if (smsAuto) {
      final result = await _messaging.sendSmsAuto(phone: phone, body: text);
      if (!context.mounted) return;
      if (result.ok) {
        message(context, 'SMS sent to ${member.fullName}.');
        return;
      }
      final open = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('SMS not sent'),
          content: Text(result.reason ?? 'SMS could not be sent.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Open SMS app'),
            ),
          ],
        ),
      );
      if (open == true) {
        final opened = await _messaging.openSmsApp(phone: phone, body: text);
        if (!opened && context.mounted) {
          message(context, 'Could not open the SMS app.');
        }
      }
      return;
    }

    final ok = await _messaging.openSmsApp(phone: phone, body: text);
    if (!ok && context.mounted) {
      message(context, 'Could not open the SMS app.');
    }
  }
}

/// Amount and note typed by the treasurer.
class PaymentInput {
  const PaymentInput({required this.amount, this.note});

  final double amount;
  final String? note;
}

class RecordPaymentDialog extends StatefulWidget {
  const RecordPaymentDialog({
    super.key,
    required this.memberName,
    required this.month,
    required this.defaultAmount,
  });

  final String memberName;
  final String month;
  final double defaultAmount;

  @override
  State<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<RecordPaymentDialog> {
  late final TextEditingController _amountController;
  final _noteController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final amount = widget.defaultAmount;
    _amountController = TextEditingController(
      text: amount == amount.roundToDouble()
          ? amount.toStringAsFixed(0)
          : amount.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter an amount greater than zero.');
      return;
    }
    final note = _noteController.text.trim();
    Navigator.pop(
      context,
      PaymentInput(amount: amount, note: note.isEmpty ? null : note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      title: const Text('Record payment'),
      content: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: keyboard > 0 ? 8 : 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${widget.memberName} — ${widget.month}',
              style: const TextStyle(
                fontSize: 15,
                color: GmpcColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Amount (GH₵)',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. part payment',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Record')),
      ],
    );
  }
}

class NonCurrentMonthDialog extends StatelessWidget {
  const NonCurrentMonthDialog({
    super.key,
    required this.month,
    required this.year,
    required this.amount,
  });

  final String month;
  final int year;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Not the current month'),
      content: Text(
        'You are recording GH₵ ${amount.toStringAsFixed(2)} for $month $year, '
        'which is not the current month. Continue?',
        style: const TextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class VoidPaymentDialog extends StatefulWidget {
  const VoidPaymentDialog({super.key, required this.month});

  final String month;

  @override
  State<VoidPaymentDialog> createState() => _VoidPaymentDialogState();
}

class _VoidPaymentDialogState extends State<VoidPaymentDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Void ${widget.month} payment'),
      content: TextField(
        controller: _reasonController,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Reason for voiding'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final reason = _reasonController.text.trim();
            if (reason.isEmpty) return;
            Navigator.pop(context, reason);
          },
          child: const Text('Void'),
        ),
      ],
    );
  }
}

/// Receipt dialog that can be saved as an image for printing or WhatsApp.
class ReceiptDialog extends StatefulWidget {
  const ReceiptDialog({
    super.key,
    required this.member,
    required this.month,
    required this.year,
    required this.amount,
    required this.paidAt,
    required this.shareText,
    required this.smsMode,
    required this.onShareSms,
    required this.onShareWhatsApp,
    this.note,
  });

  final Member member;
  final int month;
  final int year;
  final double amount;
  final String? note;
  final DateTime paidAt;
  final String shareText;
  final SmsSendMode smsMode;
  final VoidCallback onShareSms;
  final VoidCallback onShareWhatsApp;

  @override
  State<ReceiptDialog> createState() => _ReceiptDialogState();
}

class _ReceiptDialogState extends State<ReceiptDialog> {
  final _boundaryKey = GlobalKey();
  bool _saving = false;

  Future<void> _saveImage() async {
    setState(() => _saving = true);
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final base = await getApplicationDocumentsDirectory();
      final dir = Directory('${base.path}${Platform.pathSeparator}receipts');
      if (!await dir.exists()) await dir.create(recursive: true);
      final code = (widget.member.memberCode ?? 'pending').replaceAll(
        RegExp(r'[^A-Za-z0-9]+'),
        '_',
      );
      final file = File(
        '${dir.path}${Platform.pathSeparator}'
        'receipt_${code}_${monthLabels[widget.month - 1]}_${widget.year}.png',
      );
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await file.writeAsBytes(bytes);
      if (mounted) {
        WelfareActions.message(
          context,
          'Receipt image saved in Documents/receipts.',
        );
      }
    } catch (_) {
      if (mounted) {
        WelfareActions.message(context, 'Could not save the receipt image.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.member.memberCode ?? 'Pending ID';
    final date = const LiveDateService().formatDateTime(widget.paidAt);
    return AlertDialog(
      title: const Text('Payment receipt'),
      content: SingleChildScrollView(
        child: RepaintBoundary(
          key: _boundaryKey,
          child: Container(
            color: GmpcColors.background,
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.orgName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: GmpcColors.primary,
                  ),
                ),
                const Text(
                  'Welfare receipt',
                  style: TextStyle(
                    fontSize: 12,
                    color: GmpcColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.member.fullName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Code: $code', style: const TextStyle(fontSize: 15)),
                Text(
                  'Month: ${monthLabels[widget.month - 1]} ${widget.year}',
                  style: const TextStyle(fontSize: 15),
                ),
                Text(
                  'Amount: GH₵ ${widget.amount.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 15),
                ),
                if ((widget.note ?? '').isNotEmpty)
                  Text(
                    'Note: ${widget.note}',
                    style: const TextStyle(fontSize: 15),
                  ),
                Text('Date: $date', style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
        TextButton.icon(
          onPressed: _saving ? null : _saveImage,
          icon: const Icon(Icons.image_outlined, size: 18),
          label: Text(_saving ? 'Saving…' : 'Save image'),
        ),
        if (widget.smsMode != SmsSendMode.off)
          TextButton.icon(
            icon: Icon(
              widget.smsMode == SmsSendMode.auto
                  ? Icons.send_rounded
                  : Icons.sms_outlined,
              size: 18,
            ),
            label: Text(widget.smsMode == SmsSendMode.auto ? 'Auto SMS' : 'SMS'),
            onPressed: () {
              Navigator.pop(context);
              widget.onShareSms();
            },
          ),
        TextButton.icon(
          icon: const Icon(Icons.chat_outlined, size: 18),
          label: const Text('WhatsApp'),
          onPressed: () {
            Navigator.pop(context);
            widget.onShareWhatsApp();
          },
        ),
      ],
    );
  }
}
