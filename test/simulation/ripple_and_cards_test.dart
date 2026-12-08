import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/bus/sim_event.dart';
import 'package:polisim/core/decision_card.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/modules/legislature/legislature_state.dart';
import 'package:polisim/modules/persona/persona_state.dart';

import '../support/harness.dart';

void main() {
  group('Cross-system ripples', () {
    test('a scandal hits party standing, relationships and the log', () {
      final state = makeWorld(seed: 'scandal');
      final sim = makeSim(state);
      final standingBefore = state.parties.standing;
      final mentor = state.relationships.byId('npc_mentor')!;
      final loyalBefore = mentor.loyalty;

      sim.bus.emit(const SimEvent(
        EventTypes.scandalExposed,
        tick: 3,
        data: {'title': 'Expenses', 'severity': 40},
        because: 'front page',
      ));

      expect(state.parties.standing, lessThan(standingBefore));
      expect(mentor.loyalty, lessThan(loyalBefore));
      expect(sim.bus.history.any((e) => e.type == EventTypes.scandalExposed), isTrue);
    });

    test('a passed policing bill raises spending, unrest and party standing', () {
      final state = makeWorld(seed: 'bill-ripple');
      final sim = makeSim(state);
      final spendingBefore = state.economy.spending;
      final unrestBefore = state.security.unrest;
      final standingBefore = state.parties.standing;

      sim.bus.emit(const SimEvent(
        EventTypes.billPassed,
        data: {
          'title': 'Police Powers Bill',
          'playerVote': 'for',
          'effects': {'econ.spending': 5},
        },
      ));

      expect(state.economy.spending, closeTo(spendingBefore + 5, 0.001));
      expect(state.security.unrest, greaterThan(unrestBefore));
      expect(state.parties.standing, greaterThan(standingBefore));
    });

    test('a promotion moves office, unlocks patronage and lifts allies', () {
      final state = makeWorld(seed: 'promotion');
      final sim = makeSim(state);
      final beforeLoyalty = state.relationships.byId('npc_mentor')!.loyalty;

      sim.bus.emit(const SimEvent(EventTypes.promotionGained, data: {'to': 'minister'}));

      expect(state.persona.office, Office.minister);
      expect(state.persona.fame, greaterThan(5));
      expect(state.relationships.byId('npc_mentor')!.loyalty, greaterThan(beforeLoyalty));
      sim.tick();
      expect(state.patronage.appointments, isNotEmpty);
    });

    test('a recession raises unrest and the misery index feeds public mood', () {
      final state = makeWorld(seed: 'recession');
      final sim = makeSim(state);
      final unrestBefore = state.security.unrest;
      emulateRecession(state);
      expect(state.economy.publicMood, lessThan(0.2));

      sim.bus.emit(const SimEvent(EventTypes.recessionStarted));
      expect(state.security.unrest, greaterThan(unrestBefore));
    });

    test('taking a bribe creates a ledger, suspicion and press heat', () {
      final state = makeWorld(seed: 'bribe');
      final sim = makeSim(state);
      final suspicionBefore = state.corruption.suspicion;

      sim.bus.emit(const SimEvent(
        EventTypes.bribeAccepted,
        data: {'donor': 'Halvern Construction', 'amount': 4000, 'purpose': 'planning'},
      ));

      expect(state.corruption.ledgers, hasLength(1));
      expect(state.corruption.slushFund, 4000);
      expect(state.corruption.suspicion, greaterThan(suspicionBefore));
      expect(state.media.scandalHeat, greaterThan(0));
    });

    test('an imprisonment cascades through office, party and relationships', () {
      final state = makeWorld(seed: 'prison');
      final sim = makeSim(state);
      state.persona.office = Office.mp;
      sim.bus.emit(const SimEvent(EventTypes.imprisoned, data: {'weeks': 78}));

      expect(state.persona.inPrison, isTrue);
      expect(state.persona.office, Office.citizen);
      expect(state.parties.standing, lessThan(30));
      expect(state.relationships.marriageTension, greaterThan(15));
    });
  });

  group('Decision cards', () {
    test('answering a card applies effects, emits events and removes the card', () {
      final state = makeWorld(seed: 'cards');
      final sim = makeSim(state);
      final cashBefore = state.persona.cash;
      final charismaBefore = state.persona.charisma;

      state.pendingCards.add(const DecisionCard(
        id: 'test_card',
        module: 'persona',
        category: 'life',
        title: 'Test',
        body: 'Test body',
        expiresTick: 9999,
        options: [
          CardOption(
            id: 'accept',
            label: 'Accept',
            hint: 'Takes the money',
            outcome: 'You took it.',
            deltas: {'p.cash': 500, 'p.charisma': 5},
            emits: [
              {'type': EventTypes.bribeAccepted, 'donor': 'Test donor', 'amount': 500},
            ],
          ),
        ],
      ));

      final resolution = sim.resolveCard('test_card', 'accept');
      expect(resolution.applied, isTrue);
      expect(state.persona.cash, cashBefore + 500);
      expect(state.persona.charisma, charismaBefore + 5);
      expect(state.pendingCards, isEmpty);
      expect(sim.bus.history.any((e) => e.type == EventTypes.bribeAccepted), isTrue);
      expect(state.corruption.ledgers, hasLength(1));
    });

    test('cards with unmet requirements are refused and stay pending', () {
      final state = makeWorld(seed: 'gated');
      state.persona.cash = 100;
      final sim = makeSim(state);
      state.pendingCards.add(const DecisionCard(
        id: 'expensive',
        module: 'persona',
        category: 'life',
        title: 'Expensive',
        body: 'Too expensive',
        expiresTick: 9999,
        options: [
          CardOption(
            id: 'buy',
            label: 'Buy',
            hint: 'Costs more than you have',
            outcome: 'Bought',
            deltas: {'p.cash': -5000},
            requires: {'cash': 5000},
          ),
        ],
      ));

      final resolution = sim.resolveCard('expensive', 'buy');
      expect(resolution.applied, isFalse);
      expect(resolution.detail, contains('Cash'));
      expect(state.pendingCards, hasLength(1));
      expect(state.persona.cash, 100);
    });

    test('unknown cards and options are reported, not crashed on', () {
      final state = makeWorld(seed: 'unknown');
      final sim = makeSim(state);
      expect(sim.resolveCard('nope', 'nope').applied, isFalse);
    });

    test('expired cards are cleared on the next tick', () {
      final state = makeWorld(seed: 'expiry');
      final sim = makeSim(state);
      state.pendingCards.add(DecisionCard(
        id: 'old',
        module: 'persona',
        category: 'life',
        title: 'Old',
        body: 'Expired',
        expiresTick: 0,
        options: const [],
      ));
      sim.tick();
      expect(state.pendingCards.any((c) => c.id == 'old'), isFalse);
    });

    test('negotiation resolves deterministically and moves a bill', () {
      final state = makeWorld(seed: 'negotiation');
      state.persona.office = Office.mp;
      state.persona.charisma = 90;
      state.persona.influence = 20;
      state.persona.skills['dealMaking'] = 90;
      final sim = makeSim(state);
      state.legislature.bills.add(Bill(
        id: 'neg_bill',
        title: 'Negotiation Target',
        summary: 'test',
        sponsor: 'Government',
        category: 'general',
        introducedTick: state.tick,
      ));
      final before = state.legislature.bills.first.support;

      final result = sim.perform('negotiate', {'ask': 'vote', 'give': 'influence'});
      expect(result.handled, isTrue);
      expect(result.moduleId, 'negotiation');
      // Costs two influence, and a successful deal returns one.
      expect(state.persona.influence, 19);
      expect(state.legislature.bills.first.support, greaterThan(before));
    });
  });
}

/// Pushes the economy into a poor state without waiting for a real cycle.
void emulateRecession(GameState state) {
  state.economy.inRecession = true;
  state.economy.growth = -2;
  state.economy.unemployment = 11;
  state.economy.inflation = 6;
}
