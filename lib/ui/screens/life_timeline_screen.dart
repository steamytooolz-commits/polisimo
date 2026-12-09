import 'package:material_ui/material_ui.dart';

import '../../modules/life/life_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The whole life in order: one line per year that mattered.
class LifeTimelineScreen extends StatelessWidget {
  const LifeTimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Life story',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final life = state.life;
    final entries = life.log.reversed.toList();

    return PhoneScaffold(
      title: 'Life story',
      child: ListView(
        key: const Key('timeline-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: '${state.persona.name}, ${life.birthYear}-${life.deathYear ?? ''}',
            trailing: life.alive ? 'alive' : 'dead',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  life.alive
                      ? 'Age ${life.age(state.year)}. ${life.stage(state.year).label}.'
                      : 'Died at ${life.deathYear! - life.birthYear} of ${life.deathCause ?? 'unknown causes'}.',
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 6),
                Text(
                  '${life.log.length} recorded moments.',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white54),
                ),
              ],
            ),
          ),
          Panel(
            title: 'The record',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entries.isEmpty) const EmptyNote('Nothing has happened yet.'),
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            '${entry.year}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: kGold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry.text,
                            style: const TextStyle(fontSize: 12, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
