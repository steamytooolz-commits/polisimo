import 'package:material_ui/material_ui.dart';

import '../../app/game_controller.dart';

import '../../modules/crime/crime_module.dart';
import '../../modules/crime/crime_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// Crime as work: a board, a plan, a crew, a case file and a trial date.
class CrimeScreen extends StatelessWidget {
  const CrimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Crime',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final crime = state.crime;
    final plan = crime.plan;
    final caseFile = crime.caseFile;

    return PhoneScaffold(
      title: 'Crime',
      child: ListView(
        key: const Key('crime-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'The board',
            trailing: 'heat ${crime.heat}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Work comes from people who know your name. Preparation takes weeks. '
                  'The district, the crew and the police decide what happens next. '
                  'Streetwise is ${state.persona.skill('streetwise')}.',
                  style: const TextStyle(fontSize: 12, height: 1.45, color: Colors.white70),
                ),
                if (plan == null)
                  const EmptyNote('No job is in preparation. Pick one from the board below.'),
              ],
            ),
          ),
          if (plan != null)
            Panel(
              title: plan.jobName,
              trailing: plan.ready ? 'ready' : '${plan.weeksLeft} weeks left',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatBar(
                    label: 'Preparation',
                    value: plan.preparation,
                    color: plan.ready ? kMint : kGold,
                  ),
                  KeyValueRow('Approach', plan.approach),
                  KeyValueRow(
                    'Crew',
                    plan.crewIds.isEmpty
                        ? 'Nobody. You are doing this alone.'
                        : plan.crewIds
                            .map((id) => state.people.byId(id)?.name ?? 'a name the file lost')
                            .join(', '),
                  ),
                  if (plan.ready) ...[
                    const SizedBox(height: 6),
                    PrimaryButton(
                      'Carry it out',
                      icon: Icons.directions_run,
                      onPressed: () {
                        controller.act('executeCrime');
                        showToast(context, 'You went in.');
                      },
                    ),
                  ],
                ],
              ),
            ),
          if (caseFile != null && !caseFile.resolved)
            Panel(
              title: 'Case file: ${caseFile.title}',
              trailing: caseFile.stageLabel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatBar(
                    label: 'Evidence against you',
                    value: caseFile.evidence,
                    color: kCrimson,
                  ),
                  KeyValueRow(
                    'Detective',
                    state.people.byId(caseFile.detectiveId)?.name ?? 'Someone in the force',
                  ),
                  KeyValueRow('Weeks open', '${caseFile.weeksOpen}/4'),
                  const SizedBox(height: 6),
                  Text(
                    'A cheap lawyer is a gamble. A good one costs. A fixer costs more and '
                    'leaves a debt of a different kind.',
                    style: const TextStyle(fontSize: 11, height: 1.4, color: Colors.white54),
                  ),
                  const SizedBox(height: 6),
                  ActionWrap([
                    SmallAction('Cheap lawyer \$2.5k', onPressed: () {
                      controller.act('hireLawyer', {'quality': 'cheap'});
                      showToast(context, 'You hired a cheap lawyer.');
                    }),
                    SmallAction('Good lawyer \$15k', onPressed: () {
                      controller.act('hireLawyer', {'quality': 'good'});
                      showToast(context, 'You hired a good lawyer.');
                    }),
                    SmallAction('Fixer \$30k', filled: true, onPressed: () {
                      controller.act('hireLawyer', {'quality': 'fixer'});
                      showToast(context, 'The fixer took the case.');
                    }),
                  ]),
                ],
              ),
            ),
          for (final job in CrimeModule.board)
            Panel(
              title: job.name,
              trailing: Fmt.money(job.payout),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.description, style: const TextStyle(fontSize: 12.5, height: 1.42)),
                  const SizedBox(height: 5),
                  Text(
                    '${state.city.byId(job.districtId)?.name ?? job.districtId} · '
                    'risk ${job.risk} · needs streetwise ${job.skill}',
                    style: const TextStyle(fontSize: 11, color: Colors.white54),
                  ),
                  const SizedBox(height: 6),
                  ActionWrap([
                    SmallAction(
                      'Plan it quietly',
                      filled: true,
                      onPressed: () => _start(context, controller, job, 'quiet'),
                    ),
                    SmallAction(
                      'Do it loud',
                      onPressed: () => _start(context, controller, job, 'loud'),
                    ),
                  ]),
                ],
              ),
            ),
          Panel(
            title: 'What you have done',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (crime.history.isEmpty)
                  const EmptyNote('Nothing yet. The board is where a record starts.'),
                for (final line in crime.history.reversed.take(8))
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

  void _start(
    BuildContext context,
    GameController controller,
    CrimeJob job,
    String approach,
  ) {
    final state = controller.state;
    if (state == null) return;
    final crew = state.people.living
        .where((p) => p.circle == 'crime' || p.circle == 'street')
        .where((p) => p.opinion > -10)
        .toList()
      ..sort((a, b) => b.threat.compareTo(a.threat));
    controller.act('startCrime', {
      'jobId': job.id,
      'approach': approach,
      'crewId': crew.isEmpty ? null : crew.first.id,
    });
    showToast(
      context,
      crew.isEmpty
          ? 'You started planning ${job.name}.'
          : 'You started planning ${job.name} with ${crew.first.name}.',
    );
  }
}
