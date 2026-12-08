import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

class LogTab extends StatelessWidget {
  const LogTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) return const SizedBox.shrink();
    final chronicle = state.chronicle.reversed.toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Panel(
          title: 'Why things happened',
          trailing: '${state.chronicle.length} entries',
          child: Column(
            children: [
              if (chronicle.isEmpty) const EmptyNote('Nothing has happened yet.'),
              for (final entry in chronicle.take(60))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.module}: ',
                            style: const TextStyle(
                              fontSize: 10,
                              color: kGold,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              entry.text,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      if (entry.cause != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 2, top: 1),
                          child: Text(
                            'because: ${entry.cause}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontStyle: FontStyle.italic,
                              color: Colors.white38,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Panel(
          title: 'Headline events',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.feed.isEmpty) const EmptyNote('No headlines yet.'),
              for (final line in controller.feed.reversed.take(40))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(line, style: const TextStyle(fontSize: 11.5)),
                ),
            ],
          ),
        ),
        if (state.legacy.historyBook.isNotEmpty)
          Panel(
            title: 'History book',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in state.legacy.historyBook.reversed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(line, style: const TextStyle(fontSize: 11.5)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
