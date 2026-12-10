import 'sim_event.dart';

typedef EventHandler = void Function(SimEvent event);

class _Sub {
  final String owner;
  final EventHandler handler;
  const _Sub(this.owner, this.handler);
}

/// The central nervous system of the simulation.
///
/// Modules never hold references to each other: they subscribe to event names
/// and publish their own. The engine drains queued events between module ticks
/// so a decision inside one system visibly propagates into the others.
class EventBus {
  final Map<String, List<_Sub>> _subs = <String, List<_Sub>>{};

  /// Most recent events, newest last. Capped so a 60-year career does not grow
  /// without bound.
  final List<SimEvent> history = <SimEvent>[];

  /// Events emitted during the current tick, in emission order. Used by the
  /// "why" panel and the debug event-bus screen.
  final List<SimEvent> lastTick = <SimEvent>[];

  int totalEmitted = 0;
  int _depth = 0;
  static const int _maxDepth = 12;
  static const int _historyCap = 1200;

  void subscribe(String type, String owner, EventHandler handler) {
    _subs.putIfAbsent(type, () => <_Sub>[]).add(_Sub(owner, handler));
  }

  /// Subscribes to every event. Use sparingly (achievements, legacy).
  void subscribeAll(String owner, EventHandler handler) {
    subscribe('*', owner, handler);
  }

  int subscriberCount(String type) => _subs[type]?.length ?? 0;

  Iterable<String> get subscribedTypes => _subs.keys;

  void clearSubscribers() => _subs.clear();

  /// Publishes an event synchronously. Re-entrant emissions are allowed but
  /// capped to avoid runaway loops.
  void emit(SimEvent event) {
    totalEmitted++;
    lastTick.add(event);
    history.add(event);
    if (history.length > _historyCap) {
      history.removeRange(0, history.length - _historyCap);
    }
    if (_depth >= _maxDepth) return;
    _depth++;
    try {
      final direct = _subs[event.type];
      if (direct != null) {
        for (final sub in List<_Sub>.from(direct)) {
          sub.handler(event);
        }
      }
      final wild = _subs['*'];
      if (wild != null) {
        for (final sub in List<_Sub>.from(wild)) {
          sub.handler(event);
        }
      }
    } finally {
      _depth--;
    }
  }

  void beginTick() => lastTick.clear();

  List<SimEvent> recent(int count) {
    if (count >= history.length) return List<SimEvent>.from(history);
    return history.sublist(history.length - count);
  }
}
