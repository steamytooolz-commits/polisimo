import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The organisation: who is in it, what it owns, and how close the police are.
class SyndicateScreen extends StatelessWidget {
  const SyndicateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Syndicate',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final group = state.syndicate;
    final freeDistricts = state.city.districts
        .where((d) => !group.territory.contains(d.id))
        .toList();

    return PhoneScaffold(
      title: group.joined ? group.name : 'The organisation',
      child: ListView(
        key: const Key('syndicate-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: group.joined ? 'Your place' : 'The way in',
            trailing: group.joined ? group.rankLabel : 'outsider',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!group.joined) ...[
                  Text(
                    'The ${group.name} works the docks and two streets off Ash Row. '
                    'They do not recruit from adverts. They watch a job and then they ask.',
                    style: const TextStyle(fontSize: 12.5, height: 1.45),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    state.crime.jobsDone > 0 || state.persona.inPrison
                        ? 'You have done enough for them to notice.'
                        : 'Do a job, serve time, or find a favour first.',
                    style: const TextStyle(fontSize: 11.5, color: kGold),
                  ),
                  const SizedBox(height: 8),
                  SmallAction(
                    group.reportFiled ? 'You already gave a statement' : 'Join as a runner',
                    filled: true,
                    onPressed: group.reportFiled
                        ? null
                        : () {
                            controller.act('joinSyndicate');
                            showToast(context, 'You asked for work.');
                          },
                  ),
                ] else ...[
                  StatsGrid(
                    minCellWidth: 90,
                    children: [
                      StatCell(label: 'Rank', value: group.rankLabel),
                      StatCell(label: 'Income', value: '${Fmt.money(group.income)}/wk', color: kMint),
                      StatCell(
                        label: 'Police',
                        value: '${group.policePressure}',
                        color: group.policePressure > 65 ? kCrimson : null,
                      ),
                      StatCell(label: 'Loyalty', value: '${group.loyaltyAverage}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  KeyValueRow(
                    'Territory',
                    group.territory.isEmpty
                        ? 'none'
                        : group.territory
                            .map((id) => state.city.byId(id)?.name ?? id)
                            .join(', '),
                  ),
                  if (group.atWar)
                    Text(
                      'At war with ${group.warWith ?? 'a rival crew'}. People are not coming back.',
                      style: const TextStyle(fontSize: 12, color: kCrimson, height: 1.4),
                    ),
                ],
              ],
            ),
          ),
          if (!group.joined && group.reportFiled)
            Panel(
              title: 'Working with the police',
              trailing: group.policeAid >= 3 ? 'file closed' : 'step ${group.policeAid}/3',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.policeAid >= 3
                        ? 'The detective has enough. The crew is gone and a reward is waiting.'
                        : 'You gave a statement. The file needs names, dates and a second visit. '
                            'The street will notice every one.',
                    style: const TextStyle(fontSize: 12, height: 1.45, color: Colors.white70),
                  ),
                  if (group.policeAid < 3) ...[
                    const SizedBox(height: 6),
                    StatBar(label: 'Police file', value: group.policeAid * 33, color: kSteel),
                  ],
                  const SizedBox(height: 6),
                  ActionWrap([
                    if (group.policeAid < 3)
                      SmallAction('Work with the detective (2 inf)', onPressed: () {
                        controller.act('aidDetective');
                        showToast(context, 'You spent an afternoon on the file.');
                      }),
                    if (group.rewardReady)
                      SmallAction('Collect the reward', filled: true, onPressed: () {
                        controller.act('claimReward');
                        showToast(context, 'You collected the reward.');
                      }),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    'A report can bring a knock at the door. The crew knows who talked.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      color: kCrimson.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          if (!group.joined && !group.reportFiled)
            Panel(
              title: 'The police side',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'You do not have to join to hurt them. A statement to a detective starts a file. '
                    'It is slow, it needs influence, and the crew will look for the source.',
                    style: TextStyle(fontSize: 12, height: 1.45, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  EmptyNote(
                    state.people.living.any((p) => p.circle == 'crime')
                        ? 'There is a crew on the street. You could report it.'
                        : 'There is no crew to report yet.',
                  ),
                  SmallAction(
                    'Report the crew',
                    filled: true,
                    onPressed: state.people.living.any((p) => p.circle == 'crime')
                        ? () {
                            controller.act('reportCrew');
                            showToast(context, 'You made a statement.');
                          }
                        : null,
                  ),
                ],
              ),
            ),
          if (group.joined) ...[
            Panel(
              title: 'The people',
              trailing: '${group.living.length} living',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final member in group.living)
                    KeyValueRow(
                      '${state.people.byId(member.personId)?.name ?? 'a name the file lost'} '
                      '(${member.role})',
                      'loyalty ${member.loyalty}',
                      valueColor: member.loyalty < 30 ? kCrimson : null,
                    ),
                  if (group.living.isEmpty)
                    const EmptyNote('The organisation is you and a phone.'),
                ],
              ),
            ),
            Panel(
              title: 'What you can do',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (freeDistricts.isNotEmpty)
                    Text(
                      'Take a corner in ${freeDistricts.first.name}. The cost rises with every street.',
                      style: const TextStyle(fontSize: 11.5, height: 1.4, color: Colors.white60),
                    ),
                  const SizedBox(height: 5),
                  ActionWrap([
                    if (freeDistricts.isNotEmpty)
                      SmallAction('Take ${freeDistricts.first.name}', onPressed: () {
                        controller.act('takeTerritory', {'districtId': freeDistricts.first.id});
                        showToast(context, 'You made a move.');
                      }),
                    if (group.rank < 4)
                      SmallAction('Challenge the boss (3 inf)', onPressed: () {
                        controller.act('challengeBoss');
                        showToast(context, 'You asked for the room.');
                      }),
                    if (group.atWar)
                      SmallAction('Buy a truce (\$3k)', onPressed: () {
                        controller.act('makePeace');
                        showToast(context, 'You bought quiet.');
                      }),
                    SmallAction(
                      'Give evidence to the police',
                      onPressed: () {
                        controller.act('helpPolice');
                        showToast(context, 'You gave a statement.');
                      },
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    'Taking the organisation means taking its enemies. Giving evidence ends your place '
                    'and starts a different kind of danger.',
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
          Panel(
            title: 'The record',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (group.history.isEmpty)
                  const EmptyNote('No moves yet. The record starts when you make one.'),
                for (final line in group.history.reversed.take(8))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(line, style: const TextStyle(fontSize: 11.5, height: 1.35)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
