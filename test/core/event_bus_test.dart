import 'package:flutter_test/flutter_test.dart';
import 'package:polisim/core/bus/event_bus.dart';
import 'package:polisim/core/bus/sim_event.dart';

void main() {
  group('EventBus', () {
    test('delivers only to subscribers of that type', () {
      final bus = EventBus();
      final received = <String>[];
      bus.subscribe(EventTypes.billPassed, 'a', (e) => received.add('a:${e.type}'));
      bus.subscribe(EventTypes.billFailed, 'b', (e) => received.add('b:${e.type}'));

      bus.emit(const SimEvent(EventTypes.billPassed, because: 'test'));

      expect(received, ['a:${EventTypes.billPassed}']);
    });

    test('wildcard subscribers see everything', () {
      final bus = EventBus();
      var count = 0;
      bus.subscribeAll('legacy', (e) => count++);
      bus.emit(const SimEvent(EventTypes.recessionStarted));
      bus.emit(const SimEvent(EventTypes.billPassed));
      expect(count, 2);
    });

    test('re-entrant emissions are delivered without runaway recursion', () {
      final bus = EventBus();
      final seen = <String>[];
      bus.subscribe(EventTypes.billPassed, 'x', (e) {
        seen.add(e.type);
        bus.emit(const SimEvent(EventTypes.billFailed));
      });
      bus.subscribe(EventTypes.billFailed, 'y', (e) {
        seen.add(e.type);
        // Deliberately tries to bounce back forever.
        bus.emit(const SimEvent(EventTypes.billPassed));
      });

      bus.emit(const SimEvent(EventTypes.billPassed));
      expect(seen.length, lessThan(40));
      expect(seen.first, EventTypes.billPassed);
      expect(seen, contains(EventTypes.billFailed));
    });

    test('keeps payloads and reasons intact', () {
      final bus = EventBus();
      SimEvent? captured;
      bus.subscribe(EventTypes.scandalExposed, 'media', (e) => captured = e);
      bus.emit(const SimEvent(
        EventTypes.scandalExposed,
        tick: 12,
        data: {'severity': 30, 'title': 'Expenses'},
        because: 'the front page ran it',
      ));

      expect(captured, isNotNull);
      expect(captured!.n('severity'), 30);
      expect(captured!.str('title'), 'Expenses');
      expect(captured!.because, 'the front page ran it');
      expect(captured!.tick, 12);
    });

    test('history is capped but totals keep counting', () {
      final bus = EventBus();
      for (var i = 0; i < 1300; i++) {
        bus.emit(const SimEvent(EventTypes.weekAdvanced));
      }
      expect(bus.history.length, lessThanOrEqualTo(1200));
      expect(bus.totalEmitted, 1300);
      expect(bus.recent(5).length, 5);
    });

    test('events serialise', () {
      const event = SimEvent(EventTypes.electionHeld, tick: 4, data: {'playerShare': 42.5});
      final restored = SimEvent.fromJson(event.toJson());
      expect(restored.type, event.type);
      expect(restored.d('playerShare'), 42.5);
    });
  });
}
