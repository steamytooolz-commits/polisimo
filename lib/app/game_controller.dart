import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/bus/event_bus.dart';
import '../core/bus/sim_event.dart';
import '../core/decision_card.dart';
import '../core/event_text.dart';
import '../core/game_setup.dart';
import '../core/save/save_service.dart';
import '../core/save/save_store.dart';
import '../core/simulation.dart';
import '../core/state/game_state.dart';
import '../data/world_factory.dart';

/// Thin Flutter-facing shell around the pure simulation. Holds the current run,
/// forwards player intent, and keeps a readable feed of what just happened.
class GameController extends ChangeNotifier {
  final SaveService saves;
  final EventBus bus = EventBus();

  GameState? state;
  Simulation? simulation;

  final List<String> feed = [];
  final List<String> whyNotes = [];
  String? lastHeadline;
  bool gameOverAnnounced = false;

  GameController(this.saves);

  bool get hasGame => state != null && simulation != null;

  List<DecisionCard> get cards => state?.pendingCards ?? const [];

  Future<void> newGame(NewGameConfig config) async {
    final newState = WorldFactory.build(config);
    _adopt(newState);
    feed
      ..clear()
      ..add('You enter politics as a ${newState.persona.background.toLowerCase()} '
          'in ${newState.persona.region}.');
    await _autosave();
    notifyListeners();
  }

  Future<bool> load(String slot) async {
    final loaded = await saves.load(slot);
    if (loaded == null) return false;
    _adopt(loaded);
    feed
      ..clear()
      ..add('Loaded ${loaded.persona.name}, ${loaded.clock.label}.');
    notifyListeners();
    return true;
  }

  void _adopt(GameState loaded) {
    state = loaded;
    simulation = GameSetup.create(loaded, bus: bus);
    whyNotes.clear();
    gameOverAnnounced = loaded.isOver;
    lastHeadline = loaded.media.lastHeadline;
  }

  /// Runs one week. Returns true when the run has ended.
  bool advanceWeek() {
    final sim = simulation;
    final current = state;
    if (sim == null || current == null || current.isOver) return true;

    final result = sim.tick();
    _ingest(result.events);

    if (!current.isOver && current.tick % 8 == 0) {
      unawaited(_autosave());
    }
    if (current.isOver) {
      unawaited(_autosave());
    }
    notifyListeners();
    return current.isOver;
  }

  /// True when the next step should be a week, not a year: a campaign, a
  /// crisis, a prison term or a decision already waiting.
  bool get needsWeeklyAttention {
    final current = state;
    if (current == null) return false;
    return current.campaign.active ||
        current.persona.inPrison ||
        current.security.active.isNotEmpty ||
        current.pendingCards.isNotEmpty;
  }

  /// Runs a year of weeks, stopping early when something needs the player.
  bool advanceYear() {
    final current = state;
    if (current == null || simulation == null || current.isOver) return true;
    final startYear = current.year;
    var guard = 0;
    while (current.year == startYear && !current.isOver && guard < 60) {
      if (needsWeeklyAttention) break;
      final cardsBefore = current.pendingCards.length;
      final ended = advanceWeek();
      guard++;
      if (ended) return true;
      if (current.pendingCards.length > cardsBefore) break;
    }
    return current.isOver;
  }

  void advanceWeeks(int weeks) {
    for (var i = 0; i < weeks; i++) {
      if (advanceWeek()) break;
    }
  }

  CardResolution answerCard(String cardId, String optionId) {
    final sim = simulation;
    if (sim == null) {
      return const CardResolution(applied: false, headline: 'No game running.', detail: '');
    }
    final resolution = sim.resolveCard(cardId, optionId);
    if (resolution.applied) {
      feed.add(resolution.headline);
      final entries = state?.chronicle ?? [];
      if (entries.isNotEmpty) {
        final last = entries.last;
        if (last.cause != null) whyNotes.add('${last.text} (because: ${last.cause})');
      }
    }
    notifyListeners();
    return resolution;
  }

  /// Runs a general (or local) election immediately. The election centre uses
  /// this so the whole loop can be played without waiting three in-game years
  /// for the calendar to reach week 41.
  ActionResult runElection({bool local = false}) {
    final sim = simulation;
    if (sim == null) {
      return const ActionResult(handled: false, moduleId: '', events: []);
    }
    final result = sim.perform('runElection', {'local': local});
    _ingest(bus.lastTick);
    lastHeadline = state?.media.lastHeadline;
    notifyListeners();
    return result;
  }

  ActionResult act(String action, [Map<String, Object?> args = const {}]) {
    final sim = simulation;
    if (sim == null) return const ActionResult(handled: false, moduleId: '', events: []);
    final result = sim.perform(action, args);
    _ingest(bus.lastTick);
    notifyListeners();
    return result;
  }

  Future<bool> saveTo(String slot) async {
    final current = state;
    if (current == null) return false;
    await saves.save(slot, current, label: current.persona.name);
    notifyListeners();
    return true;
  }

  Future<List<SaveSlotMeta>> listSaves() => saves.list();

  Future<void> deleteSave(String slot) async {
    await saves.delete(slot);
    notifyListeners();
  }

  Future<void> _autosave() async {
    final current = state;
    if (current == null) return;
    try {
      await saves.autosave(current);
    } catch (_) {
      // Saving must never break the run.
    }
  }

  void _ingest(List<SimEvent> events) {
    final current = state;
    if (current == null) return;
    for (final event in events) {
      if (!EventText.isNotable(event)) continue;
      final importance = EventText.importance(event);
      if (importance >= 1) {
        final line = 'W${current.week} ${current.year}: ${EventText.describe(event)}';
        feed.add(line);
      }
      if (event.type == EventTypes.leakPublished) {
        lastHeadline = current.media.lastHeadline;
      }
    }
    if (current.media.lastHeadline != null && current.media.headlineTick == current.tick) {
      lastHeadline = current.media.lastHeadline;
    }
    if (feed.length > 60) feed.removeRange(0, feed.length - 60);
  }

  @override
  void dispose() {
    simulation?.dispose();
    super.dispose();
  }
}
