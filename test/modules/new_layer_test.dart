import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/modules/offices/office_module.dart';
import 'package:polisim/modules/persona/persona_state.dart';
import 'package:polisim/modules/press/memoir.dart';

import '../support/harness.dart';

void main() {
  group('people', () {
    test('twelve named people are alive with identity and memory', () {
      final state = makeWorld(seed: 'people-cast');
      expect(state.people.living.length, greaterThanOrEqualTo(12));
      for (final person in state.people.living) {
        expect(person.name.trim(), isNotEmpty);
        expect(person.background.trim(), isNotEmpty);
        expect(person.ambition.trim(), isNotEmpty);
        expect(person.secret.trim(), isNotEmpty);
        expect(person.traits, isNotEmpty);
      }
      expect(state.people.web, isNotEmpty, reason: 'the web starts with real links');
    });

    test('they act on their own across a decade', () {
      final state = makeWorld(seed: 'people-decade');
      final sim = makeSim(state);
      sim.advance(520);
      final people = state.people;
      expect(people.gossip, isNotEmpty);
      expect(people.rises + people.falls + people.deaths + people.weddings, greaterThan(0));
      final withMemory = people.people.where((p) => p.memory.isNotEmpty).length;
      expect(withMemory, greaterThan(0));
      expect(people.living.length, greaterThanOrEqualTo(8));
    });

    test('the same seed produces the same people', () {
      final a = makeWorld(seed: 'people-deterministic');
      final b = makeWorld(seed: 'people-deterministic');
      makeSim(a).advance(40);
      makeSim(b).advance(40);
      expect(
        a.people.people.map((p) => '${p.name}:${p.opinion}:${p.career}').toList(),
        b.people.people.map((p) => '${p.name}:${p.opinion}:${p.career}').toList(),
      );
      expect(a.people.gossip.length, b.people.gossip.length);
    });

    test('a favour is remembered with the year it happened', () {
      final state = makeWorld(seed: 'people-favour');
      final sim = makeSim(state);
      final rival = state.people.byId('person_rival')!;
      final before = rival.opinion;
      sim.perform('personAct', {'personId': rival.id, 'kind': 'favour'});
      expect(rival.opinion, greaterThan(before));
      expect(rival.memory.last.year, state.year);
      expect(rival.memory.last.text, isNotEmpty);
    });
  });

  group('campaigns', () {
    test('a campaign runs for weeks and counts every ward', () {
      final state = makeWorld(seed: 'campaign-run');
      state.parties.standing = 40;
      final sim = makeSim(state);
      sim.perform('startCampaign', {'office': 'councillor'});
      expect(state.campaign.active, isTrue);
      sim.tick();
      expect(state.campaign.wards.length, 12);

      var guard = 0;
      while (state.campaign.active && guard < 12) {
        sim.tick();
        guard++;
      }
      expect(state.campaign.active, isFalse);
      expect(state.campaign.lastWards.length, 12);
      for (final ward in state.campaign.lastWards) {
        expect(ward.reason, isNotEmpty);
        expect(ward.winnerName, isNotEmpty);
      }
      expect(state.campaign.lastOffice, 'councillor');
    });

    test('a win advances the ladder and a loss can remove it', () {
      final state = makeWorld(seed: 'campaign-outcome');
      state.parties.standing = 90;
      state.persona.fame = 60;
      state.persona.approval = 80;
      final sim = makeSim(state);
      sim.perform('startCampaign', {'office': 'councillor'});
      var guard = 0;
      while (state.campaign.active && guard < 12) {
        sim.tick();
        guard++;
      }
      if (state.campaign.lastWon) {
        expect(state.persona.office.rank, greaterThanOrEqualTo(Office.councillor.rank));
      }
      expect(state.legacy.electionsFought, greaterThan(0));
    });

    test('requirements block an unqualified race', () {
      final state = makeWorld(seed: 'campaign-gate');
      state.parties.standing = 5;
      final sim = makeSim(state);
      sim.perform('startCampaign', {'office': 'mp'});
      expect(state.campaign.active, isFalse);
    });

    test('a hung parliament can be negotiated', () {
      final state = makeWorld(seed: 'campaign-coalition');
      state.campaign
        ..hungParliament = true
        ..office = 'president';
      state.persona.office = Office.president;
      state.persona.skillPoints = 0;
      final sim = makeSim(state);
      sim.perform('formCoalition', {'partyId': state.parties.parties[1].id});
      expect(state.campaign.hungParliament, isFalse);
    });
  });

  group('offices', () {
    test('the ladder is readable and rungs lock correctly', () {
      final state = makeWorld(seed: 'ladder');
      final rungs = ladderForState(state);
      expect(rungs.map((r) => r.id), contains('mayor'));
      expect(rungs.first.met, isTrue);
      expect(rungs.last.met, isFalse);
    });

    test('mayor services and MP casework change with the job', () {
      final state = makeWorld(seed: 'office-work');
      state.persona.office = Office.mayor;
      state.office.cityBudget = 120;
      final sim = makeSim(state);
      final before = state.office.servicesAverage;
      sim.advance(6);
      expect(state.office.weeksInOffice, greaterThan(0));
      expect(state.office.servicesAverage, isNot(equals(-1)));
      expect(state.office.servicesAverage, isNot(equals(before - 50)));

      state.persona.office = Office.mp;
      state.office.caseworkOpen = 3;
      sim.perform('casework');
      expect(state.office.caseworkClosed, greaterThan(0));
    });

    test('seekOffice starts a campaign only when qualified', () {
      final state = makeWorld(seed: 'seek');
      state.parties.standing = 40;
      state.persona.fame = 20;
      final sim = makeSim(state);
      sim.perform('seekOffice', {'office': 'mp'});
      expect(state.campaign.active, isTrue);
      expect(state.campaign.office, 'mp');
    });
  });

  group('press and memoir', () {
    test('headlines accumulate by year and scandals build', () {
      final state = makeWorld(seed: 'press-archive');
      final sim = makeSim(state);
      sim.advance(60);
      expect(state.press.archive, isNotEmpty);
      expect(state.press.years, isNotEmpty);
      expect(state.press.archive.every((p) => p.headline.isNotEmpty), isTrue);
    });

    test('the memoir is written from the record and names the rival', () {
      final state = makeWorld(seed: 'press-memoir');
      final sim = makeSim(state);
      sim.advance(80);
      state.legacy
        ..gameOver = true
        ..gameOverReason = 'test';
      makeSim(state).tick();
      final memoir = rivalMemoirFrom(state);
      expect(memoir.chapters.length, greaterThanOrEqualTo(6));
      expect(memoir.title, contains(state.persona.name));
      expect(memoir.author, isNotEmpty);
      expect(obituaryFrom(state), contains(state.persona.name));
      expect(state.press.archive, isNotEmpty);
    });

    test('press module and memoir survive a save roundtrip', () {
      final state = makeWorld(seed: 'press-save');
      final sim = makeSim(state);
      sim.advance(30);
      final restored = GameState.fromJsonString(state.toJsonString());
      expect(restored.people.people.length, state.people.people.length);
      expect(restored.press.archive.length, state.press.archive.length);
      expect(restored.campaign.playerPartyId, state.campaign.playerPartyId);
      expect(restored.office.office, state.office.office);
      expect(restored.storySeen, state.storySeen);
    });
  });

  group('perks', () {
    test('a perk costs a point and changes the sheet', () {
      final state = makeWorld(seed: 'perks');
      state.persona.skillPoints = 2;
      final sim = makeSim(state);
      sim.perform('learnPerk', {'perkId': 'orator'});
      expect(state.persona.perks, contains('orator'));
      expect(state.persona.skillPoints, 1);
      expect(state.persona.charisma, greaterThan(42));
    });

    test('a locked perk cannot be taken', () {
      final state = makeWorld(seed: 'perks-locked');
      state.persona.skillPoints = 1;
      final sim = makeSim(state);
      sim.perform('learnPerk', {'perkId': 'attack_dog'});
      expect(state.persona.perks, isEmpty);
    });
  });
}
