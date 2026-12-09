import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/modules/legislature/legislature_state.dart';

import '../support/harness.dart';

void main() {
  group('named people move the legislature', () {
    test('bills get a named sponsor and a whipping ledger', () {
      final state = makeWorld(seed: 'npc-bills');
      final sim = makeSim(state);
      sim.advance(30);
      final sponsored = state.legislature.bills.where((b) => b.sponsorPersonId != null);
      expect(sponsored, isNotEmpty, reason: 'someone should own a bill');
      for (final bill in sponsored) {
        expect(state.people.byId(bill.sponsorPersonId!), isNotNull);
        expect(bill.whips, isNotEmpty);
        expect(bill.whips.values.every((v) => v == 'for' || v == 'against'), isTrue);
      }
    });

    test('a hostile backbencher is whipped against and can be traded', () {
      final state = makeWorld(seed: 'npc-trade');
      final sim = makeSim(state);
      sim.advance(20);
      final bill = Bill(
        id: 'bill_test',
        title: 'The Test Bill',
        summary: 'A bill for the test.',
        sponsor: 'Government',
        category: 'general',
        clauses: const ['A clause'],
        introducedTick: state.tick,
      );
      final rival = state.people.byId('person_rival')!;
      rival.opinion = -60;
      bill.whips[rival.id] = 'against';
      state.legislature.bills.add(bill);
      final before = bill.support;
      state.persona.influence = 10;

      sim.perform('tradeVote', {
        'billId': bill.id,
        'personId': rival.id,
        'offer': 'post',
      });
      expect(bill.whips[rival.id], 'for');
      expect(bill.support, greaterThan(before));
      expect(rival.opinion, greaterThan(-60));
      expect(rival.memory.last.kind, 'vote');
    });

    test('a minister with a grudge can bury a clause', () {
      final state = makeWorld(seed: 'npc-bury');
      final sim = makeSim(state);
      final enemy = state.people.byId('person_rival')!;
      enemy
        ..rank = 5
        ..opinion = -80;
      sim.advance(60);
      final buried = state.legislature.bills.where((b) => b.buriedClauses.isNotEmpty);
      expect(buried, isNotEmpty);
      for (final bill in buried) {
        final owner = state.people.byId(bill.clauseOwners[bill.buriedClauses.first]!);
        expect(owner, isNotNull);
        expect(owner!.opinion, lessThanOrEqualTo(-20));
      }
    });
  });

  group('opposition campaigns', () {
    test('rivals have money, targets and a move every week', () {
      final state = makeWorld(seed: 'oppo-ai');
      state.parties.standing = 50;
      final sim = makeSim(state);
      sim.perform('startCampaign', {'office': 'councillor'});
      sim.tick();
      expect(state.campaign.opponents, isNotEmpty);
      for (final rival in state.campaign.opponents) {
        expect(rival.funds, greaterThan(0));
        expect(rival.targetWardIds, isNotEmpty);
        expect(rival.lastMove, isNotEmpty);
      }
      expect(state.campaign.wards.any((w) => w.opponentPressure > 0), isTrue);
    });

    test('a negative ad gets an answer', () {
      final state = makeWorld(seed: 'oppo-negative');
      state.parties.standing = 50;
      state.persona.cash = 50000;
      final sim = makeSim(state);
      sim.perform('startCampaign', {'office': 'councillor'});
      sim.tick();
      sim.perform('campaignSpend', {'kind': 'negative'});
      sim.tick();
      expect(state.campaign.opponents.any((o) => o.negative), isTrue);
      expect(
        state.campaign.events.any((e) => e.kind == 'counter'),
        isTrue,
      );
    });

    test('rival pressure shows up in the ward reasons', () {
      final state = makeWorld(seed: 'oppo-result');
      state.parties.standing = 50;
      final sim = makeSim(state);
      sim.perform('startCampaign', {'office': 'councillor'});
      var guard = 0;
      while (state.campaign.active && guard < 12) {
        sim.tick();
        guard++;
      }
      expect(
        state.campaign.lastWards.any((w) => w.reason.contains('rivals spent')),
        isTrue,
      );
    });
  });

  group('living map', () {
    test('the map is drawn and follows a campaign result', () {
      final state = makeWorld(seed: 'map-result');
      state.parties.standing = 50;
      final sim = makeSim(state);
      sim.tick();
      expect(state.map.wards.length, 12);
      sim.perform('startCampaign', {'office': 'councillor'});
      var guard = 0;
      while (state.campaign.active && guard < 12) {
        sim.tick();
        guard++;
      }
      for (final result in state.campaign.lastWards) {
        final ward = state.map.wardById(result.wardId);
        expect(ward, isNotNull);
        expect(ward!.ownerPartyId, result.winnerPartyId);
        expect(ward.history, isNotEmpty);
        expect(ward.history.last.reason, isNotEmpty);
      }
    });

    test('the country ages and some wards drift over a decade', () {
      final state = makeWorld(seed: 'map-drift');
      final sim = makeSim(state);
      sim.advance(520);
      expect(state.map.regions.length, 5);
      expect(state.map.wards.every((w) => w.medianAge > 0), isTrue);
      expect(state.map.wards.any((w) => w.history.length > 1), isTrue);
    });

    test('the map survives a save roundtrip', () {
      final state = makeWorld(seed: 'map-save');
      makeSim(state).advance(60);
      final restored = GameState.fromJsonString(state.toJsonString());
      expect(restored.map.regions.length, state.map.regions.length);
      expect(restored.map.wards.length, state.map.wards.length);
      expect(restored.map.recentFlips.length, state.map.recentFlips.length);
    });
  });
}
