import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gmpc_treasurer/features/members/member_approval.dart';

void main() {
  testWidgets('pending decision buttons show approve and reject actions',
      (tester) async {
    var approved = 0;
    var rejected = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PendingDecisionButtons(
            onApprove: () => approved++,
            onReject: () => rejected++,
          ),
        ),
      ),
    );

    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pump();
    await tester.tap(find.text('Reject'));
    await tester.pump();

    expect(approved, 1);
    expect(rejected, 1);
  });

  testWidgets('pending bulk bar disables actions when nothing selected',
      (tester) async {
    var approveTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PendingBulkBar(
            total: 3,
            selectedCount: 0,
            allSelected: false,
            busy: false,
            onSelectAll: (_) {},
            onClear: () {},
            onApprove: () => approveTapped = true,
            onReject: () {},
          ),
        ),
      ),
    );

    expect(find.text('Select all (3)'), findsOneWidget);
    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pump();
    expect(approveTapped, isFalse);
  });
}
