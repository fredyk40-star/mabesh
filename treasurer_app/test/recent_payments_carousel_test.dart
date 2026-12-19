import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gmpc_treasurer/core/theme/gmpc_theme.dart';
import 'package:gmpc_treasurer/data/local/app_database.dart';
import 'package:gmpc_treasurer/data/services/live_date_service.dart';
import 'package:gmpc_treasurer/features/dashboard/recent_payments_carousel.dart';

Member _member(String id, String name) => Member(
      id: id,
      fullName: name,
      status: 'active',
      isActive: true,
      consentGiven: false,
      membershipType: 'member',
      createdAt: DateTime(2026, 1, 1),
    );

WelfarePayment _payment(String id, String memberId, int month, double amount,
        {String? note}) =>
    WelfarePayment(
      id: id,
      memberId: memberId,
      welfareYear: 2026,
      month: month,
      amount: amount,
      status: 'paid',
      note: note,
      paidAt: DateTime(2026, month, 12),
      synced: true,
    );

void main() {
  testWidgets('recent payments carousel fits, auto-slides and pauses',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final members = {
      'm1': _member('m1', 'Ama Mensah'),
      'm2': _member('m2', 'Kwame Owusu'),
      'm3': _member('m3', 'Akosua Boateng'),
    };
    final payments = [
      _payment('p3', 'm3', 3, 20, note: 'Paid at church'),
      _payment('p2', 'm2', 2, 40),
      _payment('p1', 'm1', 1, 20),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: gmpcTheme(),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              RecentPaymentsCarousel(
                payments: payments,
                membersById: members,
                year: 2026,
                dates: const LiveDateService(),
                onOpenMember: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Akosua Boateng'), findsOneWidget);
    expect(find.text('Paid at church'), findsOneWidget);
    expect(find.textContaining('Latest'), findsOneWidget);

    final pageView = tester.widget<PageView>(find.byType(PageView));
    final controller = pageView.controller!;
    final startPage = controller.page!.round();

    await tester.pump(const Duration(milliseconds: 4600));
    await tester.pump(const Duration(milliseconds: 700));
    expect(controller.page!.round(), startPage + 1);

    // Pause control stops auto-advance.
    await tester.tap(find.byTooltip('Pause slideshow'));
    await tester.pump();
    final pausedPage = controller.page!.round();
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 700));
    expect(controller.page!.round(), pausedPage);

    // Swiping still works while auto-play is paused.
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(controller.page!.round(), pausedPage + 1);

    expect(tester.takeException(), isNull);
  });
}
