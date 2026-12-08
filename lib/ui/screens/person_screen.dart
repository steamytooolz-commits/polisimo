import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// One person: who they are, what they think of you and exactly why, what they
/// want next, and what they could do to you.
class PersonScreen extends StatelessWidget {
  final String personId;

  const PersonScreen({super.key, required this.personId});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    final person = state?.people.byId(personId);
    if (state == null || person == null) {
      return const PhoneScaffold(
        title: 'Person',
        child: Center(child: Text('No such person.')),
      );
    }
    final year = state.year;
    final memory = person.memory.reversed.toList();
    final bonds = person.bonds.entries
        .where((e) => (state.people.byId(e.key)?.alive ?? false))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return PhoneScaffold(
      title: person.name,
      child: ListView(
        key: const Key('person-detail'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Biography',
            trailing: person.alive ? 'age ${person.age(year)}' : 'dead',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${person.background}. ${person.career}. '
                  '${person.traits.join(', ')}.',
                  style: const TextStyle(fontSize: 13, height: 1.45),
                ),
                const SizedBox(height: 8),
                StatsGrid(
                  minCellWidth: 92,
                  children: [
                    StatCell(
                      label: 'Opinion',
                      value: '${person.opinion > 0 ? '+' : ''}${person.opinion}',
                      color: person.opinion >= 0 ? kMint : kCrimson,
                    ),
                    StatCell(label: 'Power', value: '${person.power}'),
                    StatCell(label: 'Threat', value: '${person.threat}', color: kGold),
                    StatCell(label: 'Fame', value: '${person.fame}'),
                  ],
                ),
                if (!person.alive) ...const [
                  SizedBox(height: 8),
                  Text('Dead. Their seat is already being discussed.',
                      style: TextStyle(fontSize: 12, color: Colors.white54)),
                ],
              ],
            ),
          ),
          Panel(
            title: 'What they think of you',
            trailing: person.opinionLabel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (person.strongestMemory == null)
                  const EmptyNote('Nothing yet. That is its own kind of insult.')
                else
                  Text(
                    '"${person.strongestMemory!.text}" '
                    '(${person.strongestMemory!.year})',
                    style: const TextStyle(fontSize: 13, height: 1.45),
                  ),
                const SizedBox(height: 6),
                Text(
                  person.secretKnown == 1
                      ? 'Secret, known to you: ${person.secret}'
                      : 'You have heard a rumour about him. Nothing you could print.',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white54, height: 1.4),
                ),
              ],
            ),
          ),
          Panel(
            title: 'What they want now',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KeyValueRow('Ambition', person.ambition),
                KeyValueRow('Working on', person.goal),
                StatBar(
                  label: 'Progress to the next move',
                  value: person.goalProgress,
                  color: kGold,
                ),
                const SizedBox(height: 4),
                Text(
                  person.threat >= 45
                      ? 'They have the power to hurt you: a briefing, a primary, a leak.'
                      : 'Their reach is limited for now. It will grow.',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
                ),
              ],
            ),
          ),
          Panel(
            title: 'Their people',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bonds.isEmpty) const EmptyNote('No visible connections.'),
                for (final entry in bonds)
                  KeyValueRow(
                    state.people.byId(entry.key)?.name ?? 'Someone',
                    entry.value >= 25
                        ? 'ally (${entry.value})'
                        : entry.value <= -25
                            ? 'feud (${entry.value})'
                            : 'wary',
                    valueColor: entry.value <= -25 ? kCrimson : null,
                  ),
                if (person.family.isNotEmpty) ...const [
                  Divider(),
                ],
                for (final entry in person.family.entries)
                  KeyValueRow(
                    state.people.byId(entry.key)?.name ?? 'Family',
                    entry.value,
                    valueColor: kGold,
                  ),
              ],
            ),
          ),
          Panel(
            title: 'Memory',
            trailing: '${person.memory.length} entries',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (memory.isEmpty) const EmptyNote('They have not noticed you yet.'),
                for (final entry in memory.take(10))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.year}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: kGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.text,
                            style: const TextStyle(fontSize: 12, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Panel(
            title: 'What you can do',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ActionWrap([
                  SmallAction('Call them', onPressed: () {
                    controller.act('personAct', {'personId': person.id, 'kind': 'talk'});
                    showToast(context, 'You called ${person.name}.');
                  }),
                  SmallAction('Do a favour (2 inf)', onPressed: () {
                    controller.act('personAct', {'personId': person.id, 'kind': 'favour'});
                    showToast(context, 'You helped ${person.name}.');
                  }),
                  SmallAction('Confront them', onPressed: () {
                    controller.act('personAct', {'personId': person.id, 'kind': 'confront'});
                    showToast(context, 'You said it to their face.');
                  }),
                  SmallAction(
                    'Ask for an endorsement',
                    filled: true,
                    onPressed: () {
                      controller.act('personAct', {'personId': person.id, 'kind': 'endorse'});
                      showToast(context, 'You asked ${person.name} to say your name.');
                    },
                  ),
                  SmallAction(
                    person.secretKnown == 1 ? 'Use the secret' : 'Find the secret (1 inf)',
                    onPressed: () {
                      controller.act('personLeak', {'personId': person.id});
                      showToast(context, 'You looked for the file on ${person.name}.');
                    },
                  ),
                ]),
                const SizedBox(height: 8),
                Text(
                  'A favour costs two influence and buys goodwill. Confronting them buys nothing '
                  'but relief. Leaking a secret ends the relationship and starts a scandal.',
                  style: TextStyle(
                    fontSize: 11.5,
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
}
