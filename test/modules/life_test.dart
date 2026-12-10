import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/data/life/life_events.dart';

import '../support/harness.dart';

void main() {
  group('life catalogue', () {
    test('has hundreds of valid events across every age band', () {
      expect(lifeEvents.length, greaterThanOrEqualTo(300));
      expect(validateLifeEvents(), isEmpty);
      final bands = {
        for (final event in lifeEvents)
          if (event.minAge < 13)
            'child'
          else if (event.minAge < 20)
            'teen'
          else if (event.minAge < 30)
            'young'
          else if (event.minAge < 45)
            'adult'
          else if (event.minAge < 60)
            'middle'
          else
            'elder',
      };
      expect(bands.length, 6);
      final choices = lifeEvents.fold<int>(0, (sum, e) => sum + e.options.length);
      expect(choices, greaterThanOrEqualTo(700));
    });

    test('every event can be reached at some age', () {
      for (final event in lifeEvents) {
        final tags = <String>{};
        final pool = fittingEvents(age: event.minAge, tags: tags, seen: {});
        // Events with situation tags need those tags; the rest must be reachable.
        if (event.tags.isEmpty) {
          expect(pool.map((e) => e.id), contains(event.id));
        }
      }
    });
  });

  group('a life from birth', () {
    test('starts at age zero with politics closed', () {
      final state = makeWorld(seed: 'life-birth', startAtBirth: true);
      expect(state.life.age(state.year), 0);
      expect(state.life.politicsStarted, isFalse);
      expect(state.persona.office.name, 'citizen');
      expect(state.life.parents.length, 2);
    });

    test('political systems stay asleep until politics starts', () {
      final state = makeWorld(seed: 'life-gate', startAtBirth: true);
      final sim = makeSim(state);
      sim.advance(52 * 10);
      expect(state.legislature.bills, isEmpty);
      expect(state.elections.history, isEmpty);
      expect(state.campaign.campaignsFought, 0);
      expect(state.life.age(state.year), greaterThanOrEqualTo(9));
    });

    test('years pass, stats move and events are offered', () {
      final state = makeWorld(seed: 'life-years', startAtBirth: true);
      final sim = makeSim(state);
      sim.advance(52 * 8);
      expect(state.life.age(state.year), greaterThanOrEqualTo(7));
      expect(state.life.seenEvents, isNotEmpty);
      expect(state.life.log.length, greaterThan(3));
      expect(state.life.health, inInclusiveRange(0, 100));
      expect(state.life.happiness, inInclusiveRange(0, 100));
    });

    test('a life can be lived to the end and leaves an obituary', () {
      final state = makeWorld(seed: 'life-full', startAtBirth: true);
      final sim = makeSim(state);
      for (var year = 0; year < 110 && !state.isOver; year++) {
        sim.advance(52);
      }
      // A living child can take the family on. Either the book closes or a new
      // generation carries it, but the first life must be over.
      final tookOver = state.dynasty.generation > 1;
      if (tookOver) {
        expect(state.dynasty.chapters, isNotEmpty);
        expect(state.dynasty.generation, greaterThan(1));
      } else {
        expect(state.isOver, isTrue);
        expect(state.legacy.gameOver, isTrue);
        expect(state.legacy.epitaph, isNotNull);
      }
    });

    test('the same seed produces the same life', () {
      final a = makeWorld(seed: 'life-deterministic', startAtBirth: true);
      final b = makeWorld(seed: 'life-deterministic', startAtBirth: true);
      makeSim(a).advance(52 * 20);
      makeSim(b).advance(52 * 20);
      expect(a.life.health, b.life.health);
      expect(a.life.happiness, b.life.happiness);
      expect(a.life.seenEvents, b.life.seenEvents);
      expect(a.life.people.map((p) => p.name), b.life.people.map((p) => p.name));
    });

    test('an answered life event changes the sheet', () {
      final state = makeWorld(seed: 'life-choice', startAtBirth: true);
      final sim = makeSim(state);
      sim.tick();
      final card = state.pendingCards.firstWhere((c) => c.module == 'life');
      final before = state.life.happiness;
      final resolution = sim.resolveCard(card.id, card.options.first.id);
      expect(resolution.applied, isTrue);
      expect(state.pendingCards.any((c) => c.id == card.id), isFalse);
      expect(
        state.life.happiness != before || state.life.log.length > 1,
        isTrue,
      );
    });

    test('a life can fail: debt and crime have consequences', () {
      final state = makeWorld(seed: 'life-fail', startAtBirth: true);
      state.life.debt = 90000;
      state.persona.cash = 100;
      state.persona.criminalRecord = 90;
      final sim = makeSim(state);
      sim.advance(52 * 12);
      final bankrupt = state.life.log.any((e) => e.text.contains('bankrupt'));
      final jailed = state.persona.inPrison ||
          state.life.log.any((e) => e.text.contains('prison'));
      expect(bankrupt || jailed, isTrue);
    });

    test('politics can be started by choice at 18', () {
      final state = makeWorld(seed: 'life-politics', startAtBirth: true);
      state.clock.year = state.life.birthYear + 18;
      final sim = makeSim(state);
      sim.perform('startPolitics');
      expect(state.life.politicsStarted, isTrue);
      expect(state.life.politicsStartAge, 18);
      expect(state.persona.office.name, 'partyWorker');
    });
  });

  group('save compatibility', () {
    test('a version 1 save is migrated with politics already open', () {
      final state = makeWorld(seed: 'life-migrate');
      final json = state.toJson();
      json['version'] = 1;
      json.remove('life');
      final restored = GameState.fromJson(json);
      expect(restored.version, GameState.currentVersion);
      expect(restored.life.politicsStarted, isTrue);
      expect(restored.life.birthYear, state.persona.birthYear);
      expect(restored.life.age(restored.year), state.age);
      expect(restored.life.log.first.kind, 'migration');
    });

    test('a newer save is rejected cleanly', () {
      final state = makeWorld(seed: 'life-reject');
      final json = state.toJson();
      json['version'] = GameState.currentVersion + 1;
      expect(() => GameState.fromJson(json), throwsFormatException);
    });

    test('the life survives a save roundtrip', () {
      final state = makeWorld(seed: 'life-save', startAtBirth: true);
      makeSim(state).advance(52 * 12);
      final restored = GameState.fromJsonString(state.toJsonString());
      expect(restored.life.birthYear, state.life.birthYear);
      expect(restored.life.seenEvents, state.life.seenEvents);
      expect(restored.life.people.length, state.life.people.length);
      expect(restored.life.log.length, state.life.log.length);
    });
  });
}
