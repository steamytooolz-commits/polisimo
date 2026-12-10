import 'package:material_ui/material_ui.dart';

import '../../data/encyclopedia.dart';
import '../../modules/press/memoir.dart';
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
    final memoir = state.press.memoir.isNotEmpty && state.press.memoirTitle != null
        ? Memoir(
            title: state.press.memoirTitle!,
            author: state.press.memoirAuthor ?? 'A rival',
            chapters: state.press.memoir,
          )
        : rivalMemoirFrom(state);
    final obituary = state.press.obituary ?? obituaryFrom(state);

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
            title: 'The life',
            trailing: state.life.alive ? 'still living' : 'ended',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KeyValueRow(
                  'Born',
                  '${state.life.birthYear} in ${state.persona.region}',
                ),
                KeyValueRow(
                  'Age',
                  state.life.alive
                      ? '${state.life.age(state.year)}'
                      : '${state.life.deathYear! - state.life.birthYear} at death',
                ),
                if (state.life.deathCause != null)
                  KeyValueRow('Cause of death', state.life.deathCause!),
                KeyValueRow('Work', state.life.job),
                KeyValueRow('Education', state.life.education),
                KeyValueRow('Home', state.life.home),
                KeyValueRow('Debt', Fmt.money(state.life.debt)),
                KeyValueRow(
                  'Family',
                  '${state.life.people.where((p) => p.alive).length} living, '
                      '${state.life.children.length} children',
                ),
                if (state.life.hobbies.isNotEmpty)
                  KeyValueRow('Hobbies', state.life.hobbies.join(', ')),
                const Divider(),
                for (final entry in state.life.log.reversed.take(5))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${entry.year}: ${entry.text}',
                      style: const TextStyle(fontSize: 11.5, height: 1.4),
                    ),
                  ),
              ],
            ),
          ),
          Panel(
            title: 'The family book',
            trailing: 'generation ${state.dynasty.generation}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KeyValueRow('Family', state.dynasty.familyName.isEmpty ? 'Unnamed' : state.dynasty.familyName),
                KeyValueRow('Name value', state.dynasty.reputation.toString()),
                if (state.dynasty.heirName != null)
                  KeyValueRow('Heir', state.dynasty.heirName!),
                if (state.dynasty.inherited > 0)
                  KeyValueRow('Inherited', Fmt.money(state.dynasty.inherited)),
                for (final chapter in state.dynasty.chapters.reversed.take(3))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${chapter.name} (${chapter.born}-${chapter.died}). ${chapter.rememberedFor}',
                      style: const TextStyle(fontSize: 11.5, height: 1.4),
                    ),
                  ),
              ],
            ),
          ),
          Panel(
            title: 'The obituary',
            child: Text(
              obituary,
              style: const TextStyle(fontSize: 13, height: 1.5),
            ),
          ),
          Panel(
            title: 'The rival memoir',
            trailing: memoir.author,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  memoir.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: kGold,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Extract, written after your career ended by the person who liked you least.',
                  style: const TextStyle(fontSize: 11, color: Colors.white38, height: 1.35),
                ),
                const SizedBox(height: 8),
                for (final chapter in memoir.chapters)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      chapter,
                      style: const TextStyle(fontSize: 12.5, height: 1.5),
                    ),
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
