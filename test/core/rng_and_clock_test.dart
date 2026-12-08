import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/clock/game_clock.dart';
import 'package:polisim/core/rng/sim_rng.dart';

void main() {
  group('SimRng', () {
    test('same seed produces the same sequence', () {
      final a = SimRng(1234);
      final b = SimRng(1234);
      final first = List.generate(50, (_) => a.nextDouble());
      final second = List.generate(50, (_) => b.nextDouble());
      expect(first, second);
    });

    test('different seeds diverge', () {
      final a = SimRng(1).nextDouble();
      final b = SimRng(2).nextDouble();
      expect(a, isNot(b));
    });

    test('forks are independent of when they are created', () {
      final rootA = SimRng(99);
      final early = rootA.fork('media').nextDouble();
      rootA.nextDouble();
      final late = SimRng(99).fork('media').nextDouble();
      expect(early, late);

      final media = SimRng(99).fork('media').nextDouble();
      final economy = SimRng(99).fork('economy').nextDouble();
      expect(media, isNot(economy));
    });

    test('range and chance stay in bounds', () {
      final rng = SimRng(7);
      for (var i = 0; i < 500; i++) {
        final value = rng.range(3, 9);
        expect(value, inInclusiveRange(3, 9));
      }
      var hits = 0;
      for (var i = 0; i < 1000; i++) {
        if (rng.chance(0.25)) hits++;
      }
      expect(hits, inInclusiveRange(180, 320));
    });

    test('serialises and restores exactly', () {
      final rng = SimRng(4242);
      for (var i = 0; i < 10; i++) {
        rng.nextDouble();
      }
      final restored = SimRng.fromJson(rng.toJson());
      expect(
        List.generate(20, (_) => rng.nextDouble()),
        List.generate(20, (_) => restored.nextDouble()),
      );
    });

    test('gaussian stays near the mean', () {
      final rng = SimRng(11);
      var sum = 0.0;
      for (var i = 0; i < 2000; i++) {
        sum += rng.gaussian(0, 1);
      }
      expect((sum / 2000).abs(), lessThan(0.15));
    });
  });

  group('GameClock', () {
    test('advances weeks and years', () {
      final clock = GameClock(year: 1998, week: 51);
      clock.advance();
      expect(clock.week, 52);
      clock.advance();
      expect(clock.week, 1);
      expect(clock.year, 1999);
    });

    test('campaign season and election years', () {
      final clock = GameClock(year: 2000, week: 33);
      expect(clock.isElectionYear, isTrue);
      expect(clock.isCampaignSeason, isTrue);
      clock.week = 46;
      expect(clock.isCampaignSeason, isFalse);
    });

    test('age is derived from birth year', () {
      final clock = GameClock(year: 2020, week: 1);
      expect(clock.ageOf(1998), 22);
    });

    test('round trips through json', () {
      final clock = GameClock(year: 2011, week: 44);
      final restored = GameClock.fromJson(clock.toJson());
      expect(restored.year, 2011);
      expect(restored.week, 44);
    });
  });
}
