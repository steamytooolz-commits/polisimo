import 'package:material_ui/material_ui.dart';

import '../../modules/life/life_state.dart';
import '../../modules/persona/persona_state.dart';
import '../screens/activities_screen.dart';
import '../screens/family_screen.dart';
import '../screens/life_timeline_screen.dart';
import '../screens/money_screen.dart';
import '../screens/school_screen.dart';
import '../screens/work_screen.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/decision_sheet.dart';
import '../widgets/game_scope.dart';
import '../widgets/next_thing.dart';

/// The life hub: who you are, how old, how healthy, who you love, what you do
/// and what just happened. Politics is one panel inside it.
class LifeTab extends StatelessWidget {
  const LifeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) return const SizedBox.shrink();
    final p = state.persona;
    final life = state.life;
    final age = life.age(state.year);

    return ListView(
      key: const Key('life-list'),
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        NextThing(
          state: state,
          onOpenDecisions: () => showDecisionSheet(context),
        ),
        Panel(
          title: 'Your life',
          trailing: life.alive ? life.stage(state.year).label : 'Died at ${life.deathYear}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${p.name}, $age',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
              ),
              const SizedBox(height: 2),
              Text(
                'Born ${life.birthYear} in ${p.region}. ${life.home}.',
                style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
              ),
              if (life.deathCause != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Cause of death: ${life.deathCause}.',
                  style: const TextStyle(fontSize: 12, color: kCrimson, height: 1.4),
                ),
              ],
              const SizedBox(height: 10),
              StatsGrid(
                minCellWidth: 88,
                children: [
                  StatCell(label: 'Health', value: '${life.health}', color: Fmt.moodColor(life.health)),
                  StatCell(
                    label: 'Happiness',
                    value: '${life.happiness}',
                    color: Fmt.moodColor(life.happiness),
                  ),
                  StatCell(label: 'Smarts', value: '${life.smarts}', color: kSteel),
                  StatCell(label: 'Looks', value: '${life.looks}', color: kGold),
                  StatCell(
                    label: 'Reputation',
                    value: '${life.reputation}',
                    color: Fmt.moodColor(life.reputation),
                  ),
                  StatCell(label: 'Money', value: Fmt.money(p.cash), color: p.cash < 0 ? kCrimson : kMint),
                  StatCell(label: 'Fame', value: '${p.fame}', color: kGold),
                  StatCell(label: 'Notoriety', value: '${p.notoriety}', color: kCrimson),
                ],
              ),
              const SizedBox(height: 10),
              ActionWrap([
                SmallAction(
                  'Family',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FamilyScreen()),
                  ),
                ),
                SmallAction(
                  'School',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SchoolScreen()),
                  ),
                ),
                SmallAction(
                  'Work',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WorkScreen()),
                  ),
                ),
                SmallAction(
                  'Money and home',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MoneyScreen()),
                  ),
                ),
                SmallAction(
                  'Skills',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ActivitiesScreen()),
                  ),
                ),
              ]),
            ],
          ),
        ),
        Panel(
          title: 'Family',
          trailing: '${life.people.where((x) => x.alive).length} living',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (life.people.isEmpty) const EmptyNote('No family recorded.'),
              for (final person in life.people.where((x) => x.alive).take(5))
                KeyValueRow(
                  '${person.name} (${person.relation})',
                  '${person.age(state.year)}',
                ),
              if (life.people.length > 5)
                Text(
                  'and ${life.people.length - 5} more',
                  style: const TextStyle(fontSize: 11, color: Colors.white38),
                ),
            ],
          ),
        ),
        Panel(
          title: 'Work and money',
          trailing: life.employed ? 'employed' : (age >= 65 ? 'retired' : 'not working'),
          child: Column(
            children: [
              KeyValueRow('Job', life.job),
              KeyValueRow('Salary', life.employed ? Fmt.money(life.salary) : 'none'),
              KeyValueRow('Debt', Fmt.money(life.debt), valueColor: life.debt > 0 ? kCrimson : null),
              KeyValueRow('Home', life.home),
              KeyValueRow('Education', life.education),
            ],
          ),
        ),
        Panel(
          title: 'Politics',
          trailing: life.politicsStarted ? p.office.title : 'not started',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!life.politicsStarted) ...[
                const Text(
                  'You have a whole life to live first. Politics can start at 18, or never.',
                  style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                ),
                const SizedBox(height: 8),
                SmallAction(
                  age >= 18 ? 'Join a party' : 'Too young to join',
                  filled: true,
                  onPressed: age >= 18
                      ? () {
                          controller.act('startPolitics');
                          showToast(context, 'You joined a party. Politics is now open.');
                        }
                      : null,
                ),
              ] else ...[
                KeyValueRow('Office', p.office.title),
                KeyValueRow('Party', state.parties.playerParty?.name ?? 'Independent'),
                KeyValueRow('Approval', '${p.approval}'),
                KeyValueRow('Influence', '${p.influence}'),
                const SizedBox(height: 6),
                const Text(
                  'The Politics tab holds the ladder, bills and elections.',
                  style: TextStyle(fontSize: 11, color: Colors.white38, height: 1.35),
                ),
              ],
            ],
          ),
        ),
        Panel(
          title: 'Life story',
          trailing: '${life.log.length} entries',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (life.log.isEmpty) const EmptyNote('The story is just beginning.'),
              for (final entry in life.log.reversed.take(6))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(
                    '${entry.year}: ${entry.text}',
                    style: const TextStyle(fontSize: 12, height: 1.4),
                  ),
                ),
              const SizedBox(height: 6),
              SmallAction(
                'Read the whole life',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LifeTimelineScreen()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
