import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// A headless sweep. It plays thirty lives to the end, answers every card that
/// can be answered, and prints the numbers the balance pass is judged on.
void main() {
  test('thirty headless lives stay inside sane money, mortality and crime', () {
    final deathAges = <int>[];
    final cash = <int>[];
    var prisonLives = 0;
    var bankruptLives = 0;
    var scandalLives = 0;
    var completed = 0;
    var maxSecrets = 0;
    var maxMessages = 0;

    for (var seed = 0; seed < 30; seed++) {
      final state = makeWorld(seed: 'sweep-$seed', startAtBirth: true);
      final sim = makeSim(state);
      var choice = seed;
      var diedAge = -1;
      for (var year = 0; year < 90 && !state.isOver; year++) {
        for (var week = 0; week < 52; week++) {
          sim.tick();
          if (state.pendingCards.isNotEmpty) {
            for (final card in List.of(state.pendingCards)) {
              if (card.options.isEmpty) {
                sim.discardCard(card.id);
                continue;
              }
              final option = card.options[choice % card.options.length];
              choice++;
              final result = sim.resolveCard(card.id, option.id);
              if (!result.applied) sim.discardCard(card.id);
            }
          }
          if (!state.persona.alive && diedAge < 0) {
            diedAge = state.life.age(state.year);
          }
        }
        maxSecrets = state.cast.secrets.length > maxSecrets
            ? state.cast.secrets.length
            : maxSecrets;
        maxMessages = state.cast.messages.length > maxMessages
            ? state.cast.messages.length
            : maxMessages;
      }
      completed++;
      if (diedAge >= 0) deathAges.add(diedAge);
      cash.add(state.persona.cash);
      if (state.crime.arrests > 0 || state.crime.convictions > 0 || state.crime.caseFile != null) {
        prisonLives++;
      }
      if (state.life.flags.contains('bankrupt') || state.persona.cash < 0) {
        bankruptLives++;
      }
      if (state.cast.secrets.any((s) => s.exposed && s.subjectId == 'player')) {
        scandalLives++;
      }
      expect(state.cast.secrets.length, lessThanOrEqualTo(80));
      expect(state.cast.messages.length, lessThanOrEqualTo(80));
    }

    final averageDeath = deathAges.isEmpty
        ? 0
        : deathAges.reduce((a, b) => a + b) ~/ deathAges.length;
    final averageCash = cash.reduce((a, b) => a + b) ~/ cash.length;
    // ignore: avoid_print
    print('BALANCE lives=$completed died=${deathAges.length} '
        'avgDeath=$averageDeath prison=${(100 * prisonLives / completed).round()}% '
        'bankrupt=${(100 * bankruptLives / completed).round()}% '
        'scandal=${(100 * scandalLives / completed).round()}% '
        'avgCash=$averageCash maxSecrets=$maxSecrets maxMessages=$maxMessages');

    expect(completed, 30);
    expect(deathAges.length, greaterThan(0));
    expect(averageDeath, greaterThan(40));
    expect(averageDeath, lessThan(95));
    expect(averageCash, greaterThan(-20000));
    expect(maxSecrets, lessThanOrEqualTo(80));
    expect(maxMessages, lessThanOrEqualTo(80));
  }, timeout: const Timeout(Duration(minutes: 9)));

  test('twenty active criminal lives show the real prison risk', () {
    var prison = 0;
    var cash = 0;
    for (var seed = 0; seed < 20; seed++) {
      final state = makeWorld(seed: 'crime-sweep-$seed', startAtBirth: true);
      state.persona.skills['streetwise'] = 60;
      state.persona.cash = 2000;
      final sim = makeSim(state);
      var everInPrison = false;
      for (var year = 0; year < 45 && !state.isOver; year++) {
        if (state.persona.age(state.year) >= 18 && state.crime.plan == null) {
          sim.perform('startCrime', {
            'jobId': state.persona.skill('streetwise') > 35 ? 'smuggle' : 'pickpocket',
            'approach': 'quiet',
          });
          sim.advance(3);
          sim.perform('executeCrime');
        }
        sim.advance(49);
        if (state.persona.inPrison) everInPrison = true;
        if (state.pendingCards.isNotEmpty) {
          for (final card in List.of(state.pendingCards)) {
            if (card.options.isEmpty) {
              sim.discardCard(card.id);
            } else {
              final result = sim.resolveCard(card.id, card.options.first.id);
              if (!result.applied) sim.discardCard(card.id);
            }
          }
        }
      }
      if (everInPrison) prison++;
      cash += state.persona.cash;
    }
    // ignore: avoid_print
    print('CRIME lives=20 prison=${(100 * prison / 20).round()}% avgCash=${cash ~/ 20}');
    expect(prison, greaterThan(0));
    expect(prison, lessThan(20));
  }, timeout: const Timeout(Duration(minutes: 6)));
}
