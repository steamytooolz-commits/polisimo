import 'package:material_ui/material_ui.dart';

import '../../data/encyclopedia.dart';
import '../../modules/persona/persona_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

class EndScreen extends StatelessWidget {
  const EndScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Career summary',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final legacy = state.legacy;
    final unlocked = legacy.achievements.toSet();

    return PhoneScaffold(
      title: state.isOver ? 'The history book' : 'Career summary',
      actions: [
        IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            'Back to the menu',
            icon: Icons.home_outlined,
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          if (!state.isOver) ...[
            const SizedBox(height: 8),
            PrimaryButton(
              'Keep playing',
              filled: false,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Panel(
            title: state.isOver ? 'Obituary' : 'So far',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  legacy.epitaph ?? 'Still in the fight. Year ${state.year}, age ${state.age}.',
                  style: const TextStyle(fontSize: 14, height: 1.45),
                ),
                if (legacy.gameOverReason != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    legacy.gameOverReason!,
                    style: const TextStyle(fontSize: 12, color: kCrimson, height: 1.4),
                  ),
                ],
                const SizedBox(height: 10),
                StatsGrid(
                  minCellWidth: 96,
                  children: [
                    StatCell(label: 'Score', value: '${legacy.score}', color: kGold),
                    StatCell(label: 'Bills passed', value: '${legacy.billsPassed}'),
                    StatCell(
                      label: 'Elections',
                      value: '${legacy.electionsWon}/${legacy.electionsFought}',
                    ),
                    StatCell(label: 'Final office', value: state.persona.office.title),
                  ],
                ),
              ],
            ),
          ),
          Panel(
            title: 'Achievements',
            trailing: '${unlocked.length} of ${achievements.length}',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final achievement in achievements)
                  Pill(
                    text: achievement.name,
                    color: unlocked.contains(achievement.id) ? kGold : Colors.white24,
                  ),
              ],
            ),
          ),
          Panel(
            title: 'History book',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (legacy.historyBook.isEmpty)
                  const EmptyNote('The book is empty. A career of no consequence.'),
                for (final line in legacy.historyBook)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(line, style: const TextStyle(fontSize: 12, height: 1.35)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
