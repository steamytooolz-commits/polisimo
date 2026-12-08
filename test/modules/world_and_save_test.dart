import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/modules/persona/persona_state.dart';

import '../support/harness.dart';

void main() {
  group('WorldFactory', () {
    test('builds a full world with parties, factions, seats and constituencies', () {
      final state = makeWorld();
      expect(state.parties.parties, hasLength(5));
      expect(state.parties.playerParty, isNotNull);
      expect(state.parties.playerParty!.factions.length, greaterThan(1));
      expect(state.elections.constituencies.length, greaterThan(20));
      expect(state.relationships.living.length, greaterThan(5));
      expect(state.media.outlets.length, greaterThan(2));
      expect(state.diplomacy.countries.length, greaterThan(2));
      expect(state.legislature.totalSeats, 300);
      expect(state.persona.office, Office.partyWorker);
      expect(state.legacy.achievements, isEmpty);
    });

    test('is deterministic for the same seed', () {
      final a = makeWorld(seed: 'same-seed');
      final b = makeWorld(seed: 'same-seed');
      expect(a.parties.toJson(), b.parties.toJson());
      expect(a.relationships.toJson(), b.relationships.toJson());
      expect(a.elections.toJson(), b.elections.toJson());
      expect(a.persona.name, b.persona.name);
    });

    test('different seeds produce different worlds', () {
      final a = makeWorld(seed: 'seed-one');
      final b = makeWorld(seed: 'seed-two');
      final aNames = a.relationships.npcs.map((n) => n.name).join(',');
      final bNames = b.relationships.npcs.map((n) => n.name).join(',');
      final aSeats = a.elections.constituencies.map((c) => c.margin).join(',');
      final bSeats = b.elections.constituencies.map((c) => c.margin).join(',');
      expect('$aNames$aSeats', isNot('$bNames$bSeats'));
    });

    test('player can start in any party', () {
      for (final id in ['unity', 'labour', 'freedom', 'national', 'green']) {
        final state = makeWorld(seed: 'party-$id', partyId: id);
        expect(state.parties.playerPartyId, id);
        expect(state.parties.playerParty, isNotNull);
      }
    });

    test('every number in the fresh state is finite and in range', () {
      final state = makeWorld();
      expect(state.economy.growth.isFinite, isTrue);
      expect(state.economy.unemployment, inInclusiveRange(1, 32));
      expect(state.persona.health, inInclusiveRange(0, 100));
      expect(state.persona.approval, inInclusiveRange(0, 100));
      expect(state.corruption.suspicion, inInclusiveRange(0, 100));
      expect(state.security.unrest, inInclusiveRange(0, 100));
    });
  });

  group('save / load', () {
    test('round trips every state slice', () {
      final state = makeWorld(seed: 'save-seed');
      final sim = makeSim(state);
      sim.advance(12);

      final json = state.toJsonString();
      final restored = GameState.fromJsonString(json);

      expect(restored.toJsonString(), json);
      expect(restored.tick, state.tick);
      expect(restored.persona.cash, state.persona.cash);
      expect(restored.economy.growth, state.economy.growth);
      expect(restored.relationships.npcs.length, state.relationships.npcs.length);
    });

    test('a restored run continues identically', () {
      final original = makeWorld(seed: 'continuity');
      final originalSim = makeSim(original);
      originalSim.advance(8);

      final restored = GameState.fromJsonString(original.toJsonString());
      final restoredSim = makeSim(restored);

      originalSim.advance(14);
      restoredSim.advance(14);

      expect(restored.toJsonString(), original.toJsonString());
    });

    test('pending decision cards survive a save', () {
      final state = makeWorld(seed: 'cards-save');
      final sim = makeSim(state);
      sim.advance(20);
      final restored = GameState.fromJsonString(state.toJsonString());
      expect(restored.pendingCards.length, state.pendingCards.length);
      if (state.pendingCards.isNotEmpty) {
        expect(restored.pendingCards.first.title, state.pendingCards.first.title);
        expect(restored.pendingCards.first.options.length,
            state.pendingCards.first.options.length);
      }
    });
  });
}
