import 'package:polisim/core/game_setup.dart';
import 'package:polisim/core/simulation.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/data/world_factory.dart';

GameState makeWorld({
  String seed = 'unit-test-seed',
  String partyId = 'unity',
  String backgroundId = 'activist',
  bool ironman = false,
  bool startAtBirth = false,
}) {
  return WorldFactory.build(NewGameConfig(
    playerName: 'Test Candidate',
    backgroundId: backgroundId,
    partyId: partyId,
    seedPhrase: seed,
    ironman: ironman,
    startAtBirth: startAtBirth,
  ));
}

Simulation makeSim(GameState state) => GameSetup.create(state);

/// Runs [weeks] ticks and returns the simulation, stopping if the run ends.
Simulation run(GameState state, int weeks) {
  final sim = GameSetup.create(state);
  sim.advance(weeks);
  return sim;
}
