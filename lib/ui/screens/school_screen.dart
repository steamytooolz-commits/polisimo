import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// School, education and the things learned outside the classroom.
class SchoolScreen extends StatelessWidget {
  const SchoolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'School',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final life = state.life;
    final schoolLog = life.log.where((e) => e.kind == 'school').toList();

    return PhoneScaffold(
      title: 'School and learning',
      child: ListView(
        key: const Key('school-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Education',
            trailing: life.education,
            child: Column(
              children: [
                StatBar(label: 'Smarts', value: life.smarts, color: kSteel),
                StatBar(label: 'Grades', value: life.grades, color: kGold),
                KeyValueRow('Highest level', _educationLabel(life.education)),
                KeyValueRow('Hobbies', life.hobbies.isEmpty ? 'none yet' : life.hobbies.join(', ')),
              ],
            ),
          ),
          Panel(
            title: 'What school gave you',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (schoolLog.isEmpty)
                  const EmptyNote('No school years recorded yet.')
                else
                  for (final entry in schoolLog.reversed.take(8))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        '${entry.year}: ${entry.text}',
                        style: const TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                const SizedBox(height: 8),
                const Text(
                  'Smarts and grades open doors later: university, trade work and better jobs.',
                  style: TextStyle(fontSize: 11, color: Colors.white38, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _educationLabel(String level) => switch (level) {
        'none' => 'No schooling yet',
        'primary' => 'Primary school',
        'secondary' => 'Secondary school',
        'college' => 'College',
        'university' => 'University',
        'trade' => 'Trade qualification',
        _ => level,
      };
}
