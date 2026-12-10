import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/bus/sim_event.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/modules/cast/cast_state.dart';
import 'package:polisim/modules/dynasty/dynasty_state.dart';
import 'package:polisim/modules/life/life_state.dart';

import '../support/harness.dart';

void main() {
  group('the cast', () {
    test('has fifty named people with inner lives and three letters waiting', () {
      final state = makeWorld(seed: 'cast-size');
      expect(state.people.people.length, greaterThanOrEqualTo(45));
      expect(state.cast.inbox.length, greaterThanOrEqualTo(3));
      final withPlans = state.people.people.where((p) => p.ambitionKind.isNotEmpty);
      expect(withPlans.length, state.people.people.length);
      expect(state.people.people.any((p) => p.circle == 'family'), isTrue);
      expect(state.people.people.any((p) => p.circle == 'crime'), isTrue);
      expect(state.people.people.any((p) => p.fearKind.isNotEmpty), isTrue);
    });

    test('people act without the player, and the same seed acts the same', () {
      final a = makeWorld(seed: 'cast-deterministic');
      final b = makeWorld(seed: 'cast-deterministic');
      makeSim(a).advance(52 * 3);
      makeSim(b).advance(52 * 3);
      expect(a.cast.inbox.map((m) => m.body).toList(), b.cast.inbox.map((m) => m.body).toList());
      final plansA = a.people.living.map((p) => '${p.id}:${p.planVerb}').toList();
      final plansB = b.people.living.map((p) => '${p.id}:${p.planVerb}').toList();
      expect(plansA, plansB);
      expect(a.people.people.any((p) => p.mood != 50), isTrue);
    });

    test('a known secret can be used for money and a reputation', () {
      final state = makeWorld(seed: 'dirt');
      final subject = state.people.living.first;
      state.cast.addSecret(Secret(
        id: 'secret_test',
        subjectId: subject.id,
        kind: 'bribe',
        text: 'A receipt with a date on it.',
        year: state.year,
        severity: 3,
        holderId: subject.id,
        knownBy: [subject.id, 'player'],
      ));
      final before = state.persona.cash;
      makeSim(state).perform('blackmailSecret', {'secretId': 'secret_test'});
      expect(state.persona.cash, greaterThan(before));
      expect(state.persona.notoriety, greaterThan(0));
    });
  });

  group('the city and the weather', () {
    test('the capital has five districts that change over a year', () {
      final state = makeWorld(seed: 'city');
      expect(state.city.districts.length, 5);
      makeSim(state).advance(53);
      expect(state.city.lastDriftYear, greaterThanOrEqualTo(state.year - 1));
      expect(state.city.districts.any((d) => d.history.isNotEmpty), isTrue);
    });

    test('conditions can start and end', () {
      final state = makeWorld(seed: 'conditions');
      final sim = makeSim(state);
      sim.advance(52 * 8);
      final all = state.conditions.conditions;
      expect(all, isNotEmpty);
      expect(all.every((c) => c.weeksLeft >= 0), isTrue);
    });
  });

  group('crime, plots and the heir', () {
    test('a job can be planned and carried out, with a case or a clean result', () {
      final state = makeWorld(seed: 'crime');
      final sim = makeSim(state);
      state.persona.skills['streetwise'] = 60;
      sim.perform('startCrime', {
        'jobId': 'pickpocket',
        'approach': 'quiet',
      });
      expect(state.crime.plan, isNotNull);
      sim.advance(3);
      expect(state.crime.plan?.ready, isTrue);
      sim.perform('executeCrime');
      expect(
        state.crime.jobsDone > 0 || state.crime.caseFile != null,
        isTrue,
      );
      expect(state.crime.history, isNotEmpty);
    });

    test('a plot against an enemy runs for weeks and can end', () {
      final state = makeWorld(seed: 'plots');
      state.persona.cash = 50000;
      state.persona.ruthlessness = 60;
      final enemy = state.people.living.first..opinion = -50;
      final sim = makeSim(state);
      sim.perform('startPlot', {
        'targetId': enemy.id,
        'kind': 'sabotage',
      });
      expect(state.plots.plots, isNotEmpty);
      sim.advance(8);
      expect(state.plots.plots.any((p) => p.done || p.discovered), isTrue);
    });

    test('a child can take over the family name', () {
      final state = makeWorld(seed: 'heir');
      final oldName = state.persona.name;
      state.life.people.add(LifePerson(
        id: 'heir_test',
        name: 'Robin Voss',
        relation: 'child',
        birthYear: state.persona.birthYear + 26,
        closeness: 80,
        job: 'Student',
      ));
      state.life.deathYear = state.year;
      state.life.deathCause = 'old age';
      state.persona.alive = false;
      makeSim(state).bus.emit(const SimEvent(EventTypes.lifeEnded, data: {'age': 70}));
      expect(state.dynasty.generation, 2);
      expect(state.persona.name, 'Robin Voss');
      expect(state.persona.name, isNot(oldName));
      expect(state.persona.alive, isTrue);
      expect(state.legacy.gameOver, isFalse);
      expect(state.dynasty.chapters, isNotEmpty);
    });
  });

  group('stage c systems', () {
    test('a secret gains pressure and a new holder', () {
      final state = makeWorld(seed: 'scandal-spread');
      final subject = state.people.living.first;
      state.cast.addSecret(Secret(
        id: 'spread_test',
        subjectId: 'player',
        kind: 'bribe',
        text: 'A receipt from the car park on Mill Street, dated 4 March.',
        year: state.year,
        severity: 4,
        holderId: subject.id,
        knownBy: [subject.id, 'player'],
      ));
      final secret = state.cast.secretById('spread_test')!;
      final holders = secret.knownBy.length;
      final sim = makeSim(state);
      sim.advance(8);
      expect(secret.pressure, greaterThan(0));
      expect(secret.carrierTrail.length, greaterThan(1));
      expect(secret.carrierTrail.any((c) => c.week > 0), isTrue);
      expect(secret.knownBy.length + (secret.exposed ? 1 : 0), greaterThanOrEqualTo(holders));
      expect(state.cast.secrets.any((s) => s.id == 'spread_test'), isTrue);
    });

    test('a player can join the syndicate and then give evidence', () {
      final state = makeWorld(seed: 'syndicate-join');
      state.crime.jobsDone = 2;
      final sim = makeSim(state);
      sim.perform('joinSyndicate');
      expect(state.syndicate.joined, isTrue);
      expect(state.syndicate.rank, 1);
      expect(state.syndicate.members, isNotEmpty);
      sim.perform('helpPolice');
      expect(state.syndicate.joined, isFalse);
      expect(state.syndicate.history, isNotEmpty);
    });

    test('a player outside the crew can report it and collect the reward', () {
      final state = makeWorld(seed: 'police-path');
      state.persona.influence = 100;
      state.persona.skills['street'] = 100;
      final sim = makeSim(state);
      sim.perform('reportCrew');
      expect(state.syndicate.reportFiled, isTrue);
      expect(state.syndicate.policeAid, 1);
      expect(state.crime.caseFile, isNotNull);
      for (var i = 0; i < 30 && !state.syndicate.rewardReady; i++) {
        sim.perform('aidDetective');
      }
      expect(state.syndicate.policeAid, 3);
      expect(state.syndicate.rewardReady, isTrue);
      final before = state.persona.cash;
      sim.perform('claimReward');
      expect(state.persona.cash, before + 7500);
      expect(state.syndicate.rewardPaid, isTrue);
    });

    test('an activity spends money and raises its track', () {
      final state = makeWorld(seed: 'activity');
      state.persona.cash = 5000;
      final before = state.persona.skill('fitness');
      final sim = makeSim(state);
      sim.perform('doActivity', {'activityId': 'train_baths'});
      expect(state.persona.cash, lessThan(5000));
      expect(state.persona.skill('fitness'), greaterThan(before));
    });
  });

  group('save version five', () {
    test('a version two save is migrated with a city and a cast', () {
      final state = makeWorld(seed: 'migrate-v2');
      final json = state.toJson();
      json['version'] = 2;
      json.remove('cast');
      json.remove('city');
      json.remove('conditions');
      json.remove('crime');
      json.remove('plots');
      json.remove('dynasty');
      final loaded = GameState.fromJson(json);
      expect(loaded.cast.messages, isEmpty);
      expect(loaded.city.districts.length, 5);
      expect(loaded.crime.jobsDone, 0);
      expect(loaded.dynasty.generation, 1);
    });

    test('a version three save gains a syndicate and skill milestones', () {
      final state = makeWorld(seed: 'migrate-v3');
      final json = state.toJson();
      json['version'] = 3;
      json.remove('syndicate');
      final loaded = GameState.fromJson(json);
      expect(loaded.syndicate.joined, isFalse);
      expect(loaded.syndicate.rank, 0);
      expect(loaded.syndicate.territory, isEmpty);
      expect(loaded.persona.skill('fitness'), greaterThan(0));
    });

    test('a version four save keeps its life and closes the guide', () {
      final state = makeWorld(seed: 'migrate-v4');
      final json = state.toJson();
      json['version'] = 4;
      json.remove('guideSeen');
      final loaded = GameState.fromJson(json);
      expect(loaded.guideSeen, isTrue);
      expect(loaded.version, GameState.currentVersion);
      expect(loaded.syndicate.policeAid, 0);
      expect(loaded.syndicate.reportFiled, isFalse);
    });

    test('a newer save is rejected', () {
      final state = makeWorld(seed: 'future');
      final json = state.toJson();
      json['version'] = 99;
      expect(() => GameState.fromJson(json), throwsFormatException);
    });
  });

  group('dynasty state', () {
    test('a generation can be written and read', () {
      final state = DynastyState(
        generation: 3,
        familyName: 'Voss',
        chapters: const [
          LifeChapter(name: 'Ada Voss', born: 1950, died: 2020, rememberedFor: 'The bridge.', score: 80),
        ],
      );
      final copy = DynastyState.fromJson(state.toJson());
      expect(copy.generation, 3);
      expect(copy.chapters.single.name, 'Ada Voss');
    });
  });
}
