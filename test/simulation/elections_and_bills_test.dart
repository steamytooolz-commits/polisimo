import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/bus/sim_event.dart';
import 'package:polisim/modules/elections/election_module.dart';
import 'package:polisim/modules/legislature/legislature_state.dart';
import 'package:polisim/modules/persona/persona_state.dart';

import '../support/harness.dart';

void main() {
  group('Elections', () {
    test('a general election allocates every seat', () {
      final state = makeWorld(seed: 'election-seats');
      final sim = makeSim(state);
      final module = ElectionsModule();
      final ctx = sim.contextFor(module);

      module.runGeneralElection(ctx, local: false);

      final event = ctx.outbox.firstWhere((e) => e.type == EventTypes.electionHeld);
      final seats = event.data['seatsByParty'] as Map<String, int>;
      final total = seats.values.fold<int>(0, (a, b) => a + b);
      expect(total, 300);
      expect(seats.values.every((v) => v >= 0), isTrue);
      expect(state.elections.history, hasLength(1));
      expect(state.legacy.electionsFought, 1);
      expect(event.data['leadingPartyName'], isA<String>());
    });

    test('local elections allocate seats for the council map', () {
      final state = makeWorld(seed: 'local-election');
      final sim = makeSim(state);
      final module = ElectionsModule();
      final ctx = sim.contextFor(module);

      module.runGeneralElection(ctx, local: true);
      final event = ctx.outbox.firstWhere((e) => e.type == EventTypes.electionHeld);
      expect(event.flag('local'), isTrue);
      final total = (event.data['totalSeats'] as num).toInt();
      final seats = event.data['seatsByParty'] as Map<String, int>;
      expect(seats.values.fold<int>(0, (a, b) => a + b), total);
    });

    test('approval and fame raise the player vote share', () {
      double shareWith({required int approval, required int fame}) {
        final state = makeWorld(seed: 'approval-test');
        state.persona.approval = approval;
        state.persona.fame = fame;
        final sim = makeSim(state);
        final module = ElectionsModule();
        final ctx = sim.contextFor(module);
        module.runGeneralElection(ctx, local: false);
        return state.elections.lastVoteShare;
      }

      final popular = shareWith(approval: 92, fame: 80);
      final unpopular = shareWith(approval: 6, fame: 5);
      expect(popular, greaterThan(unpopular));
    });

    test('the election tick fires in week 41 of an election year', () {
      final state = makeWorld(seed: 'cycle');
      final sim = makeSim(state);
      // 1998 W1 -> 2000 W41 is 143 more weeks.
      sim.advance(150);
      expect(
        sim.bus.history.any((e) => e.type == EventTypes.electionHeld),
        isTrue,
        reason: 'a general election should occur in 2000',
      );
      expect(state.elections.lastElectionYear, 2000);
    });
  });

  group('Legislature', () {
    test('a bill with support passes and moves the economy', () {
      final state = makeWorld(seed: 'bill-pass');
      state.tick = 10;
      state.persona.office = Office.mp;
      state.persona.influence = 100;
      state.legislature.bills.add(Bill(
        id: 'bill_test',
        title: 'Test Finance Measure',
        summary: 'A test bill.',
        sponsor: 'Government',
        category: 'economy',
        effects: {'econ.tax': 5},
        ideologyLoad: const {'economy': 20},
        introducedTick: 0,
      ));
      final beforeTax = state.economy.taxRate;
      final sim = makeSim(state);
      sim.tick();

      final bill = state.legislature.bills.first;
      expect(bill.resolved, isTrue);
      expect(bill.passed, isTrue, reason: 'influence whipping should push it over the line');
      expect(sim.bus.history.any((e) => e.type == EventTypes.billPassed), isTrue);
      expect(state.economy.taxRate, closeTo(beforeTax + 5, 0.001));
      expect(state.legacy.billsPassed, 1);
    });

    test('player votes are recorded and missing votes count as abstention', () {
      final state = makeWorld(seed: 'bill-vote');
      state.persona.office = Office.mp;
      state.legislature.bills.add(Bill(
        id: 'bill_vote',
        title: 'Vote Test',
        summary: 'A test bill.',
        sponsor: 'Government',
        category: 'general',
        introducedTick: 0,
      ));
      final sim = makeSim(state);
      final ctx = sim.contextFor(sim.modules.firstWhere((m) => m.id == 'legislature'));
      expect(
        sim.modules.firstWhere((m) => m.id == 'legislature').handleAction(
              ctx,
              'voteBill',
              {'billId': 'bill_vote', 'vote': 'against'},
            ),
        isTrue,
      );
      expect(state.legislature.bills.first.playerVote, -1);

      sim.tick();
      final event = sim.bus.history.firstWhere((e) => e.type == EventTypes.billFailed ||
          e.type == EventTypes.billPassed);
      expect(event.str('playerVote'), 'against');
    });

    test('amending a bill softens its effects', () {
      final state = makeWorld(seed: 'bill-amend');
      state.persona.office = Office.mp;
      state.persona.influence = 20;
      state.legislature.bills.add(Bill(
        id: 'bill_amend',
        title: 'Amendment Test',
        summary: 'A test bill.',
        sponsor: 'Government',
        category: 'general',
        effects: {'econ.spending': 10},
        introducedTick: state.tick,
      ));
      final sim = makeSim(state);
      final legislature = sim.modules.firstWhere((m) => m.id == 'legislature');
      final ctx = sim.contextFor(legislature);
      legislature.handleAction(ctx, 'amendBill', {'billId': 'bill_amend'});
      expect(state.legislature.bills.first.effects['econ.spending'], 7);
      expect(state.persona.influence, 17);
    });
  });

  group('Long run stability', () {
    test('four years of weekly ticks stay sane and inside their ranges', () {
      final state = makeWorld(seed: 'long-run');
      final sim = makeSim(state);
      sim.advance(208);

      expect(state.economy.growth.isFinite, isTrue);
      expect(state.economy.unemployment, inInclusiveRange(1, 32));
      expect(state.economy.inflation, inInclusiveRange(-5, 30));
      expect(state.economy.debt, greaterThanOrEqualTo(0));
      expect(state.persona.approval, inInclusiveRange(0, 100));
      expect(state.persona.health, inInclusiveRange(0, 100));
      expect(state.media.pressRelations, inInclusiveRange(0, 100));
      expect(state.security.unrest, inInclusiveRange(0, 100));
      expect(state.parties.standing, inInclusiveRange(0, 100));
      expect(sim.bus.totalEmitted, greaterThan(200));
      expect(
        sim.bus.history.where((e) => e.type == EventTypes.weekAdvanced).length,
        208,
        reason: 'the loop should run a full four years',
      );
      // Every character slice must still serialise after a long run.
      expect(state.toJsonString(), isNotEmpty);
    });

    test('a run eventually produces decisions and history', () {
      final state = makeWorld(seed: 'decisions');
      final sim = makeSim(state);
      sim.advance(60);
      expect(state.chronicle, isNotEmpty);
      expect(sim.bus.history.any((e) => e.type == EventTypes.billProposed), isTrue);
    });
  });
}
