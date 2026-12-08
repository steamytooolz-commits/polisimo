import 'package:material_ui/material_ui.dart';

import '../../modules/offices/office_module.dart';
import '../../modules/persona/persona_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The office the player holds, with the job that comes with it.
class OfficeScreen extends StatelessWidget {
  const OfficeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Your office',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final slice = state.office;
    final persona = state.persona;
    final ladder = ladderForState(state);

    return PhoneScaffold(
      title: 'Your office',
      child: ListView(
        key: const Key('office-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: persona.office.title,
            trailing: '${slice.weeksInOffice} weeks',
            child: Text(
              _officeBlurb(persona.office),
              style: const TextStyle(fontSize: 12.5, height: 1.45, color: Colors.white70),
            ),
          ),
          if (persona.office == Office.mayor) _MayorPanel(),
          if (persona.office == Office.mp) _MpPanel(),
          if (persona.office == Office.minister) _MinisterPanel(),
          if (persona.office == Office.partyLeader) _LeaderPanel(),
          if (persona.office == Office.president) _PresidentPanel(),
          Panel(
            title: 'The ladder',
            trailing: 'you are at ${persona.office.title.toLowerCase()}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final rung in ladder)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                rung.title,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Pill(
                              text: rung.met ? 'ready' : 'locked',
                              color: rung.met ? kMint : Colors.white38,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          rung.requirement,
                          style: const TextStyle(fontSize: 11, color: Colors.white54),
                        ),
                        Text(
                          rung.unique,
                          style: const TextStyle(fontSize: 11, color: Colors.white38, height: 1.3),
                        ),
                        if (rung.met && rung.id != persona.office.name) ...[
                          const SizedBox(height: 6),
                          SmallAction(
                            'Run for ${rung.title}',
                            onPressed: () {
                              controller.act('seekOffice', {'office': rung.id});
                              showToast(context, 'You asked the party for the nomination.');
                            },
                          ),
                        ],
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

  String _officeBlurb(Office office) => switch (office) {
        Office.citizen => 'No office, no staff, no diary. Just a name people half remember.',
        Office.partyWorker =>
          'You are the person who books the hall and counts the envelopes. Every rung above you '
              'opens a new job, not a new badge.',
        Office.councillor =>
          'A ward, a small budget and a phone that never stops ringing. The city notices when you '
              'get this right.',
        Office.mayor =>
          'You run the city: a budget, four services and a public that blames you for the bins.',
        Office.mp =>
          'Constituency casework, local favours and a seat that has to be defended every four years.',
        Office.minister =>
          'A department with targets, staff, a permanent secretary and a blame line that ends at you.',
        Office.partyLeader =>
          'Factions, whips and a spill risk that rises every time the polls fall.',
        Office.president =>
          'Cabinet, crises and the country. Every decision is national now.',
      };
}

class _MayorPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final slice = controller.state!.office;
    return Panel(
      title: 'City hall',
      trailing: '${slice.cityBudget} in the fund',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final entry in slice.services.entries)
            StatBar(
              label: entry.key,
              value: entry.value,
              color: entry.value >= 50 ? kMint : kCrimson,
            ),
          const SizedBox(height: 6),
          Text(
            slice.serviceVerdict,
            style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
          ),
          const SizedBox(height: 8),
          ActionWrap([
            for (final service in slice.services.keys)
              SmallAction(
                'Fund ${service.toLowerCase()} (10)',
                onPressed: () {
                  controller.act('mayorAllocate', {'service': service, 'amount': 10});
                  showToast(context, 'You moved money into $service.');
                },
              ),
            SmallAction(
              'Raise the city levy',
              filled: true,
              onPressed: () {
                controller.act('mayorRaiseTax');
                showToast(context, 'The levy is up. So is the anger.');
              },
            ),
          ]),
        ],
      ),
    );
  }
}

class _MpPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final slice = controller.state!.office;
    return Panel(
      title: 'Constituency office',
      trailing: '${slice.caseworkOpen} open',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatsGrid(
            minCellWidth: 92,
            children: [
              StatCell(label: 'Open cases', value: '${slice.caseworkOpen}'),
              StatCell(label: 'Closed', value: '${slice.caseworkClosed}', color: kMint),
              StatCell(label: 'Local favours', value: '${slice.favoursDone}'),
              StatCell(
                label: 'Neglect',
                value: '${slice.neglect}',
                color: Fmt.moodColor(100 - slice.neglect),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            slice.caseworkOpen > 5
                ? 'The queue is longer than the week. People are starting to write to the paper.'
                : 'The queue is under control. Your agent is almost pleased.',
            style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
          ),
          const SizedBox(height: 8),
          ActionWrap([
            SmallAction(
              'Work a case',
              filled: true,
              onPressed: () {
                controller.act('casework');
                showToast(context, 'One more constituent helped.');
              },
            ),
            SmallAction(
              'Local favour (1 inf)',
              onPressed: () {
                controller.act('localFavour');
                showToast(context, 'The council fixed the pavement.');
              },
            ),
          ]),
        ],
      ),
    );
  }
}

class _MinisterPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final slice = controller.state!.office;
    return Panel(
      title: slice.departmentName,
      trailing: 'staff ${slice.staff}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatBar(
            label: 'Target: ${slice.deptTarget}',
            value: (slice.deptProgress * 100 / (slice.deptTarget == 0 ? 1 : slice.deptTarget))
                .round()
                .clamp(0, 100),
            caption: '${slice.deptProgress}/${slice.deptTarget}',
            color: kGold,
          ),
          StatBar(
            label: 'Blame on your desk',
            value: slice.blame,
            color: kCrimson,
          ),
          const SizedBox(height: 6),
          ActionWrap([
            SmallAction(
              'Push the department (2 inf)',
              filled: true,
              onPressed: () {
                controller.act('deptPush');
                showToast(context, 'The department moved. Two directors left.');
              },
            ),
            SmallAction(
              'Hire an adviser (\$1.2k)',
              onPressed: () {
                controller.act('hireStaff');
                showToast(context, 'A new special adviser starts Monday.');
              },
            ),
            SmallAction(
              'Defend it on the morning round',
              onPressed: () {
                controller.act('defendDepartment');
                showToast(context, 'You took the questions yourself.');
              },
            ),
          ]),
        ],
      ),
    );
  }
}

class _LeaderPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state!;
    final slice = state.office;
    final party = state.parties.playerParty;
    return Panel(
      title: 'The leadership',
      trailing: 'spill risk ${slice.spillRisk}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatBar(label: 'Party discipline', value: state.parties.discipline),
          StatBar(
            label: 'Spill risk',
            value: slice.spillRisk,
            color: slice.spillRisk > 55 ? kCrimson : kGold,
          ),
          if (party != null) ...[
            const SizedBox(height: 6),
            for (final faction in party.factions)
              KeyValueRow('${faction.name} (${faction.size}%)', '${faction.loyalty}'),
          ],
          const SizedBox(height: 8),
          ActionWrap([
            SmallAction(
              'Send the whips (2 inf)',
              filled: true,
              onPressed: () {
                controller.act('whip');
                showToast(context, 'The whips are out.');
              },
            ),
            SmallAction(
              'Call a spill',
              onPressed: () {
                controller.act('callSpill');
                showToast(context, 'You called their bluff, or yours.');
              },
            ),
          ]),
        ],
      ),
    );
  }
}

class _PresidentPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final slice = controller.state!.office;
    return Panel(
      title: 'The cabinet',
      trailing: slice.coalitionGovernment ? 'coalition' : 'single party',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (slice.cabinet.isEmpty)
            const EmptyNote('No cabinet yet. It forms after the first full week.')
          else
            for (final post in slice.cabinet)
              KeyValueRow(
                post.title,
                '${post.holderName} (${post.competence})',
                valueColor: post.loyalty < 40 ? kCrimson : null,
              ),
          if (slice.crises.isNotEmpty) ...[
            const Divider(),
            const Text(
              'LIVE CRISES',
              style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: kCrimson),
            ),
            for (final crisis in slice.crises)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(crisis, style: const TextStyle(fontSize: 12, height: 1.35)),
              ),
          ],
          const SizedBox(height: 8),
          ActionWrap([
            SmallAction(
              'Hold a cabinet meeting',
              filled: true,
              onPressed: () {
                controller.act('cabinetMeeting');
                showToast(context, 'The cabinet met. Nobody leaked, yet.');
              },
            ),
            SmallAction(
              'Handle the first crisis',
              onPressed: () {
                controller.act('handleCrisis');
                showToast(context, 'You took the crisis into your own hands.');
              },
            ),
          ]),
        ],
      ),
    );
  }
}
