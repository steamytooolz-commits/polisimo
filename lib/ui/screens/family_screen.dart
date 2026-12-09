import 'package:material_ui/material_ui.dart';

import '../../modules/life/life_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The people in the player's own life, with their ages, closeness and whether
/// they are still alive.
class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Family',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final life = state.life;
    final groups = <String, List<LifePerson>>{
      'Partner': life.people.where((p) => p.relation == 'spouse' || p.relation == 'partner').toList(),
      'Children': life.children,
      'Parents': life.parents,
      'Siblings': life.siblings,
      'Friends': life.friends,
      'Other': life.people
          .where((p) => ![
                'spouse',
                'partner',
                'child',
                'mother',
                'father',
                'sibling',
                'friend',
              ].contains(p.relation))
          .toList(),
    };

    return PhoneScaffold(
      title: 'Family',
      child: ListView(
        key: const Key('family-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Your people',
            trailing: '${life.people.where((p) => p.alive).length} living',
            child: Text(
              life.married
                  ? 'You are married to ${life.partner?.name ?? 'your partner'}.'
                  : (life.partner != null
                      ? 'You are with ${life.partner!.name}.'
                      : 'You are not married.'),
              style: const TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
          for (final entry in groups.entries)
            if (entry.value.isNotEmpty)
              Panel(
                title: entry.key,
                trailing: '${entry.value.length}',
                child: Column(
                  children: [
                    for (final person in entry.value) _PersonRow(person: person, year: state.year),
                  ],
                ),
              ),
          if (life.people.isEmpty)
            const Panel(
              title: 'Nobody yet',
              child: Text(
                'Family and friends appear as your life goes on.',
                style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final LifePerson person;
  final int year;

  const _PersonRow({required this.person, required this.year});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${person.name} - ${person.relation}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: person.alive ? Colors.white : Colors.white38,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Pill(
                text: person.alive ? '${person.age(year)}' : 'died at ${person.age(year)}',
                color: person.alive ? kSteel : kCrimson,
              ),
            ],
          ),
          if (person.alive) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: (person.closeness / 100).clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: const Color(0xFF262B39),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      person.closeness > 55 ? kMint : kGold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'closeness ${person.closeness}',
                  style: const TextStyle(fontSize: 9.5, color: Colors.white38),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              person.job,
              style: const TextStyle(fontSize: 10.5, color: Colors.white38, height: 1.3),
            ),
          ],
        ],
      ),
    );
  }
}
