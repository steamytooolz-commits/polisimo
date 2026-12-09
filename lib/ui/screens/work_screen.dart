import 'package:material_ui/material_ui.dart';

import '../../modules/persona/persona_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The day job: what you do, what it pays and when you can stop.
class WorkScreen extends StatelessWidget {
  const WorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Work',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final life = state.life;
    final age = life.age(state.year);
    final workLog = life.log.where((e) => e.kind == 'work').toList();

    return PhoneScaffold(
      title: 'Work',
      child: ListView(
        key: const Key('work-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Your job',
            trailing: life.employed ? 'employed' : 'not working',
            child: Column(
              children: [
                KeyValueRow('Role', life.job),
                KeyValueRow('Salary', life.employed ? Fmt.money(life.salary) : 'none'),
                KeyValueRow('Career level', '${life.jobLevel}'),
                KeyValueRow('Age', '$age'),
                if (life.politicsStarted) KeyValueRow('Political office', state.persona.office.title),
              ],
            ),
          ),
          Panel(
            title: 'Work history',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (workLog.isEmpty)
                  const EmptyNote('No jobs yet. School comes first.')
                else
                  for (final entry in workLog.reversed.take(10))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        '${entry.year}: ${entry.text}',
                        style: const TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
              ],
            ),
          ),
          if (life.employed && age >= 55)
            Panel(
              title: 'Retirement',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'You can stop working now. The pension is smaller than the salary.',
                    style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  SmallAction(
                    'Retire now',
                    filled: true,
                    onPressed: () {
                      controller.act('retireNow');
                      showToast(context, 'You retired.');
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
