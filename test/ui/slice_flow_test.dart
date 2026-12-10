import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:polisim/app/game_controller.dart';
import 'package:polisim/core/decision_card.dart';
import 'package:polisim/core/save/save_service.dart';
import 'package:polisim/core/save/save_store.dart';
import 'package:polisim/main.dart';
import 'package:polisim/modules/legislature/legislature_state.dart';

/// One unbroken playable slice, driven only through the phone UI:
/// character creation -> game screen -> decision card -> bill -> election ->
/// end-of-career summary.
void main() {
  testWidgets('the vertical slice can be played from start to summary', (tester) async {
    tester.view.physicalSize = const Size(393, 851);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 20);
    addTearDown(tester.view.reset);

    final controller = GameController(SaveService(MemorySaveStore()));
    await tester.pumpWidget(PolisimApp(controller: controller));
    await tester.pumpAndSettle();

    // 1. Character creation.
    await tester.tap(find.text('Start a new career'));
    await tester.pumpAndSettle();
    // Quick start: turn off "start at birth" so the political slice is immediate.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Enter politics'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Ada Voss');
    await tester.tap(find.text('Enter politics'));
    await tester.pumpAndSettle();
    // The first-run guide opens once. The slice skips it and gets to work.
    if (find.text('Skip').evaluate().isNotEmpty) {
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
    }

    // 2. Main game screen with the weekly action.
    expect(find.text('Next year'), findsOneWidget);
    expect(controller.hasGame, isTrue);
    expect(controller.state!.persona.name, 'Ada Voss');

    // 3. A weekly decision card, answered through the sheet.
    controller.state!.pendingCards.add(const DecisionCard(
      id: 'slice_card',
      module: 'persona',
      category: 'life',
      title: 'A quiet Sunday',
      body: 'Nothing is scheduled. It will not last.',
      expiresTick: 99,
      options: [
        CardOption(
          id: 'rest',
          label: 'Rest',
          hint: 'Health up.',
          outcome: 'You slept for eleven hours.',
          deltas: {'p.health': 2},
        ),
      ],
    ));
    // One real week passes, which surfaces the desk banner in the HUD.
    expect(controller.advanceWeek(), isFalse);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('waiting on your desk'));
    await tester.pumpAndSettle();
    expect(find.text('A quiet Sunday'), findsOneWidget);
    await tester.tap(find.text('Rest'));
    await tester.pumpAndSettle();
    expect(controller.cards, isEmpty);
    await tester.tap(find.text('Back to the week'));
    await tester.pumpAndSettle();

    // 4. One bill, voted on and resolved by a real week of debate.
    controller.state!.legislature.bills.add(Bill(
      id: 'slice_bill',
      title: 'Public Housing Act',
      summary: 'Funds 40,000 new social homes over four years.',
      sponsor: 'Government',
      category: 'welfare',
      effects: const {'econ.spending': 8},
      clauses: const ['Housing bonds issued'],
      introducedTick: 0,
    ));
    await tester.tap(find.text('Politics'));
    await tester.pumpAndSettle();
    final politicsList = find.byKey(const Key('politics-list'));
    for (var i = 0; i < 8; i++) {
      if (find.text('Public Housing Act').evaluate().isNotEmpty) break;
      await tester.drag(politicsList, const Offset(0, -280));
      await tester.pumpAndSettle();
    }
    expect(find.text('Public Housing Act'), findsOneWidget);
    await tester.tap(find.text('Public Housing Act'));
    await tester.pumpAndSettle();
    expect(find.text('DIVISION'), findsOneWidget);

    await tester.tap(find.text('Vote for'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Advance a week to vote'));
    await tester.pumpAndSettle();

    final bill = controller.state!.legislature.bills.firstWhere((b) => b.id == 'slice_bill');
    expect(bill.resolved, isTrue);
    expect(bill.playerVote, 1);
    expect(controller.state!.clock.week, greaterThan(1));

    await tester.pageBack();
    await tester.pumpAndSettle();

    // 5. One election, held from the election centre.
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Election centre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Election centre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hold the general election'));
    await tester.pumpAndSettle();

    expect(controller.state!.elections.history, hasLength(1));
    expect(controller.state!.elections.lastElectionYear, greaterThan(0));
    expect(find.text('LAST RESULT'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // 6. End-of-career summary.
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Career summary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Career summary'));
    await tester.pumpAndSettle();
    expect(find.text('Career summary'), findsOneWidget);
    expect(find.text('Back to the menu'), findsOneWidget);

    await tester.tap(find.text('Back to the menu'));
    await tester.pumpAndSettle();
    expect(find.text('POLISIM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
