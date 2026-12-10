import 'package:material_ui/material_ui.dart';

import '../../core/state/game_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// Plans with names on them. The screen shows what you know, what you suspect
/// and what you can start yourself.
class PlotsScreen extends StatelessWidget {
  const PlotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Plots',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final plots = state.plots.known;
    final enemies = state.people.enemies;

    return PhoneScaffold(
      title: 'Plots',
      child: ListView(
        key: const Key('plots-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'The quiet room',
            trailing: '${state.plots.plotsLanded} landed',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A plan takes weeks. Agents can refuse, talk or ask for more. '
                  'If it lands, the people who loved the target will remember your name.',
                  style: const TextStyle(fontSize: 12, height: 1.45, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                SmallAction(
                  'Hire a researcher (2 influence)',
                  onPressed: () {
                    controller.act('investigatePlots');
                    showToast(context, 'You paid for answers.');
                  },
                ),
              ],
            ),
          ),
          if (plots.isEmpty)
            const Panel(
              title: 'Nothing on paper',
              child: EmptyNote('No plot has a name yet. That does not mean the room is empty.'),
            ),
          for (final plot in plots)
            Panel(
              title: '${plot.kindLabel} · ${_name(state, plot.plotterId)}',
              trailing: plot.done ? 'finished' : '${plot.step}/${plot.stepsTotal}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plot.motive,
                    style: const TextStyle(fontSize: 12.5, height: 1.42),
                  ),
                  const SizedBox(height: 6),
                  KeyValueRow('Planned by', _name(state, plot.plotterId)),
                  KeyValueRow('Target', plot.targetId == 'player' ? 'You' : _name(state, plot.targetId)),
                  KeyValueRow('Risk of discovery', '${plot.risk}'),
                  if (plot.agentIds.isNotEmpty)
                    KeyValueRow(
                      'Agents',
                      plot.agentIds
                          .map((id) => _name(state, id))
                          .join(', '),
                    ),
                  if (plot.done)
                    const Text('It is over. The consequences are not.',
                        style: TextStyle(fontSize: 11.5, color: kCrimson)),
                  if (!plot.done && plot.plotterId == 'player') ...[
                    const SizedBox(height: 6),
                    SmallAction(
                      'Stop this plan',
                      onPressed: () {
                        controller.act('abandonPlot', {'plotId': plot.id});
                        showToast(context, 'You stopped it.');
                      },
                    ),
                  ],
                ],
              ),
            ),
          Panel(
            title: 'Plan something',
            trailing: '${enemies.length} enemies',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (enemies.isEmpty)
                  const EmptyNote('Nobody hates you enough to be worth the risk.')
                else
                  for (final enemy in enemies.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            enemy.name,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          ActionWrap([
                            SmallAction('Sabotage \$1.5k', onPressed: () {
                              controller.act('startPlot', {
                                'targetId': enemy.id,
                                'kind': 'sabotage',
                                'agentId': _agentFor(state, enemy.id),
                              });
                              showToast(context, 'You started planning.');
                            }),
                            SmallAction('Frame \$5k', onPressed: () {
                              controller.act('startPlot', {
                                'targetId': enemy.id,
                                'kind': 'framing',
                                'agentId': _agentFor(state, enemy.id),
                              });
                              showToast(context, 'You started planning.');
                            }),
                            SmallAction('Murder \$12k', onPressed: () {
                              controller.act('startPlot', {
                                'targetId': enemy.id,
                                'kind': 'murder',
                                'agentId': _agentFor(state, enemy.id),
                              });
                              showToast(context, 'You said the words.');
                            }),
                          ]),
                        ],
                      ),
                    ),
                const SizedBox(height: 4),
                Text(
                  'Sabotage is cheap and survivable. Framing uses the police. Murder is a '
                  'different life from the one after it.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: kCrimson.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _name(GameState state, String id) {
    if (id == 'player') return 'You';
    return state.people.byId(id)?.name ?? 'a name the file lost';
  }

  String? _agentFor(GameState state, String targetId) {
    final pool = state.people.living
        .where((p) => p.id != targetId && p.opinion > 20)
        .toList();
    return pool.isEmpty ? null : pool.first.id;
  }
}
