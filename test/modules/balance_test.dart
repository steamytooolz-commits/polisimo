import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  test('a headless life from birth stays inside sane money, health and mortality', () {
    final state = makeWorld(seed: 'balance-run', startAtBirth: true);
    final sim = makeSim(state);
    var years = 0;
    while (years < 70 && !state.isOver) {
      sim.advance(52);
      years++;
      expect(state.life.health, inInclusiveRange(0, 100));
      expect(state.life.happiness, inInclusiveRange(0, 100));
      expect(state.life.debt, inInclusiveRange(0, 500000));
      expect(state.persona.cash, greaterThan(-50000));
      expect(state.persona.cash, lessThan(50000000));
      if (years >= 60) break;
    }
    expect(years, greaterThan(30));
    expect(state.dynasty.generation, greaterThanOrEqualTo(1));
  });
}
