import 'dart:async';

import 'bus/event_bus.dart';
import 'bus/sim_event.dart';
import 'decision_card.dart';
import 'effects.dart';
import 'module.dart';
import 'rng/sim_rng.dart';
import 'state/game_state.dart';

/// Outcome of answering a decision card.
class CardResolution {
  final bool applied;
  final String headline;
  final String detail;
  final List<SimEvent> events;

  const CardResolution({
    required this.applied,
    required this.headline,
    required this.detail,
    this.events = const [],
  });
}

/// Runs the weekly tick loop and routes every event through the bus.
///
/// The engine is the only component that knows the module list; modules
/// communicate exclusively through state reads and events.
class Simulation {
  final EventBus bus;
  final GameState state;
  final List<SimModule> modules;
  final Map<String, SimRng> _rngs = {};
  final StreamController<SimEvent> _live = StreamController<SimEvent>.broadcast();
  int _ticksRun = 0;

  /// Modules that only run once the player has entered politics. A life can be
  /// lived from birth to death without any of them waking up.
  static const _politicalModules = {
    'parties',
    'elections',
    'campaign',
    'legislature',
    'offices',
    'people',
    'press',
    'corruption',
    'security',
    'diplomacy',
    'intelligence',
    'patronage',
    'negotiation',
  };

  bool _active(SimModule module) =>
      state.life.politicsStarted || !_politicalModules.contains(module.id);

  Simulation({required this.bus, required this.state, required this.modules}) {
    _wire();
  }

  Stream<SimEvent> get liveEvents => _live.stream;

  int get ticksRun => _ticksRun;

  SimulationStepResult tick() {
    if (state.isOver) {
      return const SimulationStepResult(events: [], cardsAdded: 0);
    }
    final before = bus.history.length;
    final cardsBefore = state.pendingCards.length;
    state.tick++;
    state.clock.advance();
    bus.beginTick();

    final ordered = List<SimModule>.from(modules)
      ..sort((a, b) => a.order.compareTo(b.order));
    for (final module in ordered) {
      if (state.isOver) break;
      if (!_active(module)) continue;
      final ctx = contextFor(module);
      module.onTick(ctx);
      _flush(ctx);
    }
    _persistRngs();
    _expireCards();
    _ticksRun++;

    final newEvents = before >= bus.history.length
        ? List<SimEvent>.from(bus.history)
        : bus.history.sublist(before);
    return SimulationStepResult(
      events: newEvents,
      cardsAdded: state.pendingCards.length - cardsBefore,
    );
  }

  /// Steps forward [weeks] weeks, stopping early if the run ends.
  List<SimEvent> advance(int weeks) {
    final all = <SimEvent>[];
    for (var i = 0; i < weeks; i++) {
      if (state.isOver) break;
      all.addAll(tick().events);
    }
    return all;
  }

  SimContext contextFor(SimModule module) => SimContext(
        state: state,
        rng: stream(module.id),
        bus: bus,
        moduleId: module.id,
      );

  SimRng stream(String name) {
    return _rngs.putIfAbsent(name, () {
      final saved = state.rngStreams[name];
      if (saved is Map) {
        return SimRng.fromJson(Map<String, Object?>.from(saved));
      }
      return SimRng(SimRng.hashString('${state.seedPhrase}::$name'));
    });
  }

  /// Applies a card answer. All writes go through the shared effect language so
  /// every system stays reachable from authored content.
  CardResolution resolveCard(String cardId, String optionId) {
    DecisionCard? card;
    for (final c in state.pendingCards) {
      if (c.id == cardId) card = c;
    }
    if (card == null) {
      return const CardResolution(
        applied: false,
        headline: 'That decision is no longer on the table.',
        detail: '',
      );
    }
    CardOption? option;
    for (final o in card.options) {
      if (o.id == optionId) option = o;
    }
    if (option == null) {
      return const CardResolution(applied: false, headline: 'Unknown option.', detail: '');
    }
    if (!EffectsApplier.meetsRequirements(state, option.requires)) {
      return CardResolution(
        applied: false,
        headline: 'You cannot do that yet.',
        detail: EffectsApplier.unmetReason(state, option.requires),
      );
    }

    final ctx = SimContext(state: state, rng: stream(card.module), bus: bus, moduleId: card.module);
    EffectsApplier.apply(ctx, option.deltas);
    for (final emit in option.emits) {
      final type = emit['type'] as String?;
      if (type == null) continue;
      final data = Map<String, Object?>.from(emit)..remove('type');
      ctx.emit(type, data: data, because: option.label);
    }
    ctx.note(option.outcome, cause: option.label);
    state.pendingCards.removeWhere((c) => c.id == cardId);
    _flush(ctx);
    _persistRngs();

    return CardResolution(
      applied: true,
      headline: option.outcome,
      detail: option.hint,
      events: List<SimEvent>.from(bus.lastTick),
    );
  }

  void discardCard(String cardId) {
    state.pendingCards.removeWhere((c) => c.id == cardId);
  }

  /// Routes a UI action ("voteFor", "negotiate", "investigate", ...) to
  /// whichever module owns it, then publishes anything it emitted.
  ActionResult perform(String action, [Map<String, Object?> args = const {}]) {
    for (final module in modules) {
      if (!_active(module)) continue;
      final ctx = contextFor(module);
      if (module.handleAction(ctx, action, args)) {
        final types = ctx.outbox.map((e) => e.type).toList();
        _flush(ctx);
        _persistRngs();
        return ActionResult(
          handled: true,
          moduleId: module.id,
          events: types,
        );
      }
    }
    return const ActionResult(handled: false, moduleId: '', events: []);
  }

  void _flush(SimContext ctx) {
    var guard = 0;
    while (ctx.outbox.isNotEmpty && guard < 200) {
      guard++;
      final batch = List<SimEvent>.from(ctx.outbox);
      ctx.outbox.clear();
      for (final event in batch) {
        bus.emit(event);
        _live.add(event);
      }
    }
  }

  void _expireCards() {
    state.pendingCards.removeWhere((card) => card.expiresTick <= state.tick);
    if (state.pendingCards.length > 6) {
      final overflow = state.pendingCards.length - 6;
      state.pendingCards.removeRange(0, overflow);
    }
  }

  void _persistRngs() {
    _rngs.forEach((name, rng) => state.storeRng(name, rng));
  }

  void _wire() {
    for (final module in modules) {
      for (final type in module.interests) {
        bus.subscribe(type, module.id, (event) {
          // Legacy still needs the death event after the run is over.
          if (!_active(module)) return;
          final ctx = contextFor(module);
          module.onEvent(ctx, event);
          _flush(ctx);
        });
      }
    }
  }

  void dispose() {
    _live.close();
  }
}

class ActionResult {
  final bool handled;
  final String moduleId;
  final List<String> events;

  const ActionResult({required this.handled, required this.moduleId, required this.events});
}

class SimulationStepResult {
  final List<SimEvent> events;
  final int cardsAdded;

  const SimulationStepResult({required this.events, required this.cardsAdded});

  List<SimEvent> get significant =>
      events.where((e) => e.type != EventTypes.weekAdvanced).toList();
}
