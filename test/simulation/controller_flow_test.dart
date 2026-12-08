import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/app/game_controller.dart';
import 'package:polisim/core/decision_card.dart';
import 'package:polisim/core/save/save_service.dart';
import 'package:polisim/core/save/save_store.dart';
import 'package:polisim/core/state/game_state.dart';
import 'package:polisim/data/world_factory.dart';
import 'package:polisim/modules/persona/persona_state.dart';

GameController makeController() => GameController(SaveService(MemorySaveStore()));

void main() {
  group('controller slice logic', () {
    test('a new game starts in week 1 and the week advances', () async {
      final controller = makeController();
      await controller.newGame(const NewGameConfig(
        playerName: 'Slice Tester',
        seedPhrase: 'controller-flow',
      ));
      expect(controller.state!.clock.year, 1998);
      expect(controller.state!.clock.week, 1);

      final ended = controller.advanceWeek();
      expect(ended, isFalse);
      expect(controller.state!.clock.week, 2);
      expect(controller.feed, isNotEmpty);
    });

    test('answering a card applies its effects and removes it', () async {
      final controller = makeController();
      await controller.newGame(const NewGameConfig(
        playerName: 'Slice Tester',
        seedPhrase: 'card-flow',
      ));
      controller.state!.pendingCards.add(const DecisionCard(
        id: 'flow_card',
        module: 'persona',
        category: 'life',
        title: 'A quiet Sunday',
        body: 'Nothing is scheduled.',
        expiresTick: 99,
        options: [
          CardOption(
            id: 'rest',
            label: 'Rest',
            hint: 'Health up.',
            outcome: 'You slept for eleven hours.',
            deltas: {'p.health': 2, 'p.cash': -100},
          ),
        ],
      ));
      final beforeHealth = controller.state!.persona.health;

      final resolution = controller.answerCard('flow_card', 'rest');

      expect(resolution.applied, isTrue);
      expect(controller.cards, isEmpty);
      expect(controller.state!.persona.health, beforeHealth + 2);
    });

    test('an election run through the controller records a result', () async {
      final controller = makeController();
      await controller.newGame(const NewGameConfig(
        playerName: 'Slice Tester',
        seedPhrase: 'election-flow',
      ));

      final result = controller.runElection();

      expect(result.handled, isTrue);
      expect(controller.state!.elections.history, hasLength(1));
      expect(controller.state!.elections.lastElectionYear, 1998);
      expect(controller.state!.legacy.electionsFought, 1);
      expect(controller.state!.elections.lastVoteShare, greaterThan(0));
      expect(controller.state!.elections.lastSeatsWon, greaterThanOrEqualTo(0));
      expect(controller.state!.elections.lastLeadingPartyName, isNotNull);
    });

    test('the new election summary survives a save and load', () async {
      final store = MemorySaveStore();
      final controller = GameController(SaveService(store));
      await controller.newGame(const NewGameConfig(
        playerName: 'Slice Tester',
        seedPhrase: 'election-save',
      ));
      controller.runElection();
      final expected = controller.state!;
      await controller.saveTo('slot_1');

      final loaded = await SaveService(store).load('slot_1');
      expect(loaded, isNotNull);
      expect(loaded!.elections.lastWon, expected.elections.lastWon);
      expect(loaded.elections.lastVoteShare, expected.elections.lastVoteShare);
      expect(loaded.elections.lastLeadingPartyName, expected.elections.lastLeadingPartyName);

      final json = loaded.toJsonString();
      final restored = GameState.fromJsonString(json);
      expect(restored.elections.lastWon, expected.elections.lastWon);
      expect(restored.elections.lastSeatsWon, expected.elections.lastSeatsWon);
    });

    test('a finished career stops advancing and reports itself over', () async {
      final controller = makeController();
      await controller.newGame(const NewGameConfig(
        playerName: 'Slice Tester',
        seedPhrase: 'dead-run',
      ));
      controller.state!.legacy
        ..gameOver = true
        ..gameOverReason = 'Retired in disgrace.';
      controller.state!.persona.office = Office.citizen;

      expect(controller.state!.isOver, isTrue);
      expect(controller.advanceWeek(), isTrue);
      expect(controller.state!.clock.week, 1);
    });
  });
}
