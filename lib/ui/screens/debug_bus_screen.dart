import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// Live view of the event bus: what was published, in what order, and why.
class DebugBusScreen extends StatelessWidget {
  const DebugBusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final bus = controller.bus;
    final state = controller.state;
    final events = bus.history.reversed.take(120).toList();

    return PhoneScaffold(
      title: 'Event bus',
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Bus statistics',
            child: Column(
              children: [
                KeyValueRow('Events emitted', '${bus.totalEmitted}'),
                KeyValueRow('Events in history buffer', '${bus.history.length}'),
                KeyValueRow('This tick', '${bus.lastTick.length}'),
                KeyValueRow('Subscribed event names', '${bus.subscribedTypes.length}'),
                KeyValueRow('Tick', state == null ? '-' : '${state.tick}'),
                KeyValueRow(
                  'Sim RNG draws',
                  state == null ? '-' : '${controller.simulation?.stream('root').draws ?? 0}',
                ),
              ],
            ),
          ),
          Panel(
            title: 'Subscribers',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final type in bus.subscribedTypes.toList()..sort())
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Text(
                      '$type  (${bus.subscriberCount(type)})',
                      style: const TextStyle(fontSize: 11, color: Colors.white60),
                    ),
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'LIVE FEED (newest first)',
              style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: kGold),
            ),
          ),
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyNote('No events yet. Advance a week or start a career.'),
            ),
          for (final event in events)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 2, 12, 2),
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: event.type.startsWith('Bill') || event.type.startsWith('Election')
                    ? kPanelHigh
                    : kPanel,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Pill(text: event.type, color: _colourFor(event.type)),
                      ),
                      const SizedBox(width: 6),
                      Text('t${event.tick}',
                          style: const TextStyle(fontSize: 10, color: Colors.white38)),
                    ],
                  ),
                  if (event.data.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        event.data.entries
                            .map((e) => '${e.key}: ${e.value}')
                            .join('  |  '),
                        style: const TextStyle(fontSize: 10.5, color: Colors.white60),
                      ),
                    ),
                  if (event.because != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        'because: ${event.because}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontStyle: FontStyle.italic,
                          color: kGold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static Color _colourFor(String type) {
    if (type.startsWith('Election') || type.contains('Bill')) return kMint;
    if (type.contains('Scandal') || type.contains('Bribe') || type.contains('Investigation')) {
      return kCrimson;
    }
    if (type.contains('Recession') || type.contains('Riot') || type.contains('Coup')) {
      return kCrimson;
    }
    if (type.contains('Promotion') || type.contains('ElectionWon')) return kGold;
    return kSteel;
  }
}
