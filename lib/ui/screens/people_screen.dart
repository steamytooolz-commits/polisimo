import 'package:material_ui/material_ui.dart';

import '../../modules/people/people_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';
import 'person_screen.dart';

/// The cast: everyone with a name, a career and an opinion of the player.
class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'People',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final people = state.people;
    final movers = people.movers;

    return ListView(
      key: const Key('people-list'),
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Panel(
          title: 'The room',
          trailing: '${people.activeCount} active',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${people.rises} rises, ${people.falls} falls, ${people.deaths} deaths so far. '
                'They keep their own calendars.',
                style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
              ),
              const SizedBox(height: 8),
              ActionWrap([
                SmallAction(
                  'Your allies (${people.allies.length})',
                  onPressed: () => _filtered(context, 'Allies'),
                ),
                SmallAction(
                  'Your enemies (${people.enemies.length})',
                  onPressed: () => _filtered(context, 'Enemies'),
                ),
              ]),
            ],
          ),
        ),
        Panel(
          title: 'Relationship web',
          trailing: '${people.web.length} links',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (people.web.isEmpty)
                const EmptyNote('No links yet. Let a few years pass.'),
              for (final bond in people.web.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        bond.kind == 'feud'
                            ? Icons.bolt
                            : bond.kind == 'alliance'
                                ? Icons.handshake_outlined
                                : Icons.favorite_outline,
                        size: 15,
                        color: bond.kind == 'feud' ? kCrimson : kMint,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${bond.a.name} - ${bond.b.name}',
                          style: const TextStyle(fontSize: 11.5, height: 1.35),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        bond.label,
                        style: const TextStyle(fontSize: 10.5, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        for (final person in movers)
          _PersonTile(person: person, year: state.year),
        if (movers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: EmptyNote('Nobody left. The world is very quiet.'),
          ),
      ],
    );
  }

  void _filtered(BuildContext context, String title) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _FilteredPeopleScreen(title: title),
    ));
  }
}

class _PersonTile extends StatelessWidget {
  final Person person;
  final int year;

  const _PersonTile({required this.person, required this.year});

  @override
  Widget build(BuildContext context) {
    return CardList(
      children: [
        CardTile(
          title: '${person.name}, ${person.age(year)}',
          subtitle: '${person.career} - ${person.opinionLabel} '
              '(${person.opinion > 0 ? '+' : ''}${person.opinion})',
          icon: person.isHostile ? Icons.person_off_outlined : Icons.person_outline,
          iconColor: person.isHostile
              ? kCrimson
              : (person.isAlly ? kMint : kGold),
          trailing: Pill(
            text: person.partyId.toUpperCase(),
            color: kSteel,
          ),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => PersonScreen(personId: person.id),
          )),
        ),
      ],
    );
  }
}

class _FilteredPeopleScreen extends StatelessWidget {
  final String title;

  const _FilteredPeopleScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    if (state == null) {
      return PhoneScaffold(title: title, child: const SizedBox.shrink());
    }
    final list = title == 'Allies' ? state.people.allies : state.people.enemies;
    return PhoneScaffold(
      title: title,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20, top: 6),
        children: [
          if (list.isEmpty) const EmptyNote('Nobody in this list yet.'),
          for (final person in list)
            _PersonTile(person: person, year: state.year),
        ],
      ),
    );
  }
}
