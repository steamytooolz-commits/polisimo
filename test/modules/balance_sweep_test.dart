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

  test('legal work and crime pay differently over twenty pairs of lives', () {
    var legalCash = 0;
    var crimeCash = 0;
    var legalAt30 = 0;
    var crimeAt30 = 0;
    var legalDeaths = 0;
    var crimeDeaths = 0;
    var prison = 0;

    void answerAll(dynamic sim, dynamic state) {
      if (state.pendingCards.isEmpty) return;
      for (final card in List.of(state.pendingCards)) {
        if (card.options.isEmpty) {
          sim.discardCard(card.id);
        } else {
          final result = sim.resolveCard(card.id, card.options.first.id);
          if (!result.applied) sim.discardCard(card.id);
        }
      }
    }

    for (var seed = 0; seed < 20; seed++) {
      // A legal life: one steady job from 18, no crime.
      final legal = makeWorld(seed: 'pair-$seed', startAtBirth: true);
      final legalSim = makeSim(legal);
      var legalStarted = false;
      for (var year = 0; year < 45 && !legal.isOver; year++) {
        if (!legalStarted && legal.life.age(legal.year) >= 18) {
          legalStarted = true;
          legal.life
            ..employed = true
            ..job = 'Warehouse shift'
            ..salary = 16000
            ..home = 'rented flat';
        }
        legalSim.advance(52);
        answerAll(legalSim, legal);
        if (legal.life.age(legal.year) == 30) legalAt30 += legal.persona.cash;
      }
      legalCash += legal.persona.cash;
      if (!legal.life.alive) legalDeaths++;

      // A criminal life: the same seed, no legal wage, a job every year.
      final crime = makeWorld(seed: 'pair-$seed', startAtBirth: true);
      crime.persona.skills['streetwise'] = 60;
      crime.persona.cash = 2000;
      final crimeSim = makeSim(crime);
      var everInPrison = false;
      for (var year = 0; year < 45 && !crime.isOver; year++) {
        if (crime.persona.age(crime.year) >= 18 && crime.crime.plan == null) {
          crimeSim.perform('startCrime', {
            'jobId': crime.persona.skill('streetwise') > 35 ? 'smuggle' : 'pickpocket',
            'approach': 'quiet',
          });
          crimeSim.advance(3);
          crimeSim.perform('executeCrime');
          crimeSim.advance(49);
        } else {
          crimeSim.advance(52);
        }
        answerAll(crimeSim, crime);
        if (crime.persona.inPrison) everInPrison = true;
        if (crime.life.age(crime.year) == 30) crimeAt30 += crime.persona.cash;
      }
      crimeCash += crime.persona.cash;
      if (!crime.life.alive) crimeDeaths++;
      if (everInPrison) prison++;
    }

    // ignore: avoid_print
    print('COMPARE legal avgCash=${legalCash ~/ 20} cashAt30=${legalAt30 ~/ 20} '
        'deaths=$legalDeaths/20 | crime avgCash=${crimeCash ~/ 20} '
        'cashAt30=${crimeAt30 ~/ 20} deaths=$crimeDeaths/20 '
        'prison=${(100 * prison / 20).round()}%');
    expect(prison, greaterThan(0));
    expect(prison, lessThan(20));
    expect(legalCash, greaterThan(-200000));
    expect(crimeCash, greaterThan(-200000));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
