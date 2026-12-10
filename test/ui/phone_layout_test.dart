import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:polisim/app/game_controller.dart';
import 'package:polisim/core/decision_card.dart';
import 'package:polisim/core/save/save_service.dart';
import 'package:polisim/core/save/save_store.dart';
import 'package:polisim/data/world_factory.dart';
import 'package:polisim/main.dart';
import 'package:polisim/modules/legislature/legislature_state.dart';
import 'package:polisim/ui/screens/bill_screen.dart';
import 'package:polisim/ui/screens/creation_screen.dart';
import 'package:polisim/ui/screens/election_screen.dart';
import 'package:polisim/ui/screens/end_screen.dart';
import 'package:polisim/ui/screens/game_screen.dart';
import 'package:polisim/ui/screens/menu_screen.dart';
import 'package:polisim/ui/theme.dart';
import 'package:polisim/ui/widgets/game_scope.dart';

/// The three phone sizes the owner cares about.
const _sizes = <String, Size>{
  'small 360x640': Size(360, 640),
  'pixel 393x851': Size(393, 851),
  'large 430x932': Size(430, 932),
};

void main() {
  Future<GameController> pumpScreen(
    WidgetTester tester,
    Size size,
    double scale,
    Widget home, {
    bool startGame = true,
    void Function(GameController controller)? prepare,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    // A realistic cutout and gesture bar, so SafeArea is actually exercised.
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 20);
    addTearDown(tester.view.reset);

    final controller = GameController(SaveService(MemorySaveStore()));
    if (startGame) {
      await controller.newGame(const NewGameConfig(playerName: 'Test Candidate', seedPhrase: 'phone-layout'));
      controller.state!.guideSeen = true;
    }
    prepare?.call(controller);
    await tester.pumpWidget(
      GameScope(
        notifier: controller,
        child: MaterialApp(
          theme: polisimTheme,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return controller;
  }

  void expectNoOverflow(WidgetTester tester, String where) {
    final error = tester.takeException();
    expect(error, isNull, reason: 'overflow or exception on $where');
  }

  group('phone screens never overflow', () {
    for (final entry in _sizes.entries) {
      for (final scale in const [1.0, 1.5]) {
        final label = '${entry.key} @ ${scale}x';

        testWidgets('menu - $label', (tester) async {
          await pumpScreen(tester, entry.value, scale, const MenuScreen(), startGame: false);
          expectNoOverflow(tester, 'menu $label');
          expect(find.text('POLISIM'), findsOneWidget);
        });

        testWidgets('character creation - $label', (tester) async {
          await pumpScreen(tester, entry.value, scale, const CreationScreen(), startGame: false);
          expectNoOverflow(tester, 'creation $label');
          expect(find.text('Begin a life'), findsOneWidget);
        });

        testWidgets('game screen and every tab - $label', (tester) async {
          final controller = await pumpScreen(tester, entry.value, scale, const GameScreen());
          final state = controller.state!;
          state.legislature.bills.add(Bill(
            id: 'bill_ui',
            title: 'Public Housing Act',
            summary: 'Funds 40,000 new social homes over four years.',
            sponsor: 'Government',
            category: 'welfare',
            effects: const {'econ.spending': 8, 'p.unemployment': -3},
            clauses: const ['Housing bonds issued', 'Rent caps in urban districts'],
          ));
          state.elections.history.clear();
          state.elections.lastElectionYear = 2002;
          state.elections.lastVoteShare = 41.6;
          state.elections.lastTurnout = 58.2;
          state.elections.lastWon = true;
          state.elections.lastLeadingPartyName = 'National Unity Party';
          await tester.pumpAndSettle();
          expectNoOverflow(tester, 'life $label');

          for (final tab in ['Politics', 'World', 'Log']) {
            await tester.tap(find.text(tab).last);
            await tester.pumpAndSettle();
            expectNoOverflow(tester, '$tab tab $label');
          }
        });

        testWidgets('decision sheet - $label', (tester) async {
          final controller = await pumpScreen(tester, entry.value, scale, const GameScreen());
          controller.state!.pendingCards.add(const DecisionCard(
            id: 'card_ui',
            module: 'media',
            category: 'world',
            title: 'A reporter wants a comment about the housing contracts',
            body: 'She has a folder, a photographer and a deadline. You have a phone '
                'and ninety seconds to decide how this story starts.',
            expiresTick: 99,
            options: [
              CardOption(
                id: 'talk',
                label: 'Answer honestly and take the hit',
                hint: 'Integrity up, press heat down.',
                outcome: 'The story ran with your quote on page two.',
                deltas: {'p.integrity': 3, 'media.heat': -4},
              ),
              CardOption(
                id: 'hide',
                label: 'Hide behind the press office',
                hint: 'Nothing today. Suspicion tomorrow.',
                outcome: 'The press office issued two lines and a denial.',
                deltas: {'media.press': -3},
              ),
            ],
          ));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Decisions'));
          await tester.pumpAndSettle();
          expectNoOverflow(tester, 'decision sheet $label');
          expect(find.textContaining('A reporter wants a comment'), findsOneWidget);
        });

        testWidgets('election centre - $label', (tester) async {
          final controller = await pumpScreen(tester, entry.value, scale, const ElectionScreen());
          controller.runElection();
          await tester.pumpAndSettle();
          expectNoOverflow(tester, 'election centre $label');
          expect(find.text('LAST RESULT'), findsOneWidget);
        });

        testWidgets('bill screen - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const BillScreen(billId: 'bill_detail'),
            prepare: (controller) {
              controller.state!.legislature.bills.add(Bill(
                id: 'bill_detail',
                title: 'Climate Transition Act',
                summary: 'Phases out coal and subsidises renewables.',
                sponsor: 'Government',
                category: 'environment',
                effects: const {'econ.spending': 5, 'econ.inflation': 2},
                clauses: const ['Coal phase-out by 2040', 'Green investment bank'],
              ));
            },
          );
          expectNoOverflow(tester, 'bill screen $label');
          expect(find.text('Climate Transition Act'), findsOneWidget);
        });

        testWidgets('end of career summary - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const EndScreen(),
            prepare: (controller) {
              controller.state!.legacy
                ..score = 42
                ..billsPassed = 3
                ..electionsWon = 1
                ..electionsFought = 2
                ..epitaph = 'A career of small rooms and long memories.'
                ..gameOver = true
                ..gameOverReason = 'Lost the leadership and the seat in the same year.';
              controller.state!.legacy.historyBook
                  .add('1998: Joined the party as a worker.');
              controller.state!.legacy.historyBook.add('2002: Entered the house.');
            },
          );
          expectNoOverflow(tester, 'end screen $label');
          expect(find.text('The history book'), findsOneWidget);
        });
      }
    }
  });

  group('Android back behaviour', () {
    testWidgets('back pops the creation screen instead of leaving the app', (tester) async {
      tester.view.physicalSize = const Size(393, 851);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final controller = GameController(SaveService(MemorySaveStore()));
      await tester.pumpWidget(PolisimApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start a new career'));
      await tester.pumpAndSettle();
      expect(find.text('Begin a life'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Begin a life'), findsNothing);
      expect(find.text('POLISIM'), findsOneWidget);
    });

    testWidgets('back dismisses an open decision sheet', (tester) async {
      tester.view.physicalSize = const Size(393, 851);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final controller = GameController(SaveService(MemorySaveStore()));
      await controller.newGame(const NewGameConfig(
        playerName: 'Back Tester',
        seedPhrase: 'back-button',
      ));
      controller.state!.guideSeen = true;
      controller.state!.pendingCards.add(const DecisionCard(
        id: 'card_back',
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
      await tester.pumpWidget(
        GameScope(
          notifier: controller,
          child: MaterialApp(theme: polisimTheme, home: const GameScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Decisions'));
      await tester.pumpAndSettle();
      expect(find.text('A quiet Sunday'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('A quiet Sunday'), findsNothing);
      expect(find.text('Next week'), findsOneWidget);
    });
  });
}

