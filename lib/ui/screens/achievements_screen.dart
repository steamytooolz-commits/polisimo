import 'package:material_ui/material_ui.dart';

import '../../data/encyclopedia.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final unlocked = controller.state?.legacy.achievements.toSet() ?? const <String>{};
    return PhoneScaffold(
      title: 'Achievements',
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20, top: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Text(
              '${unlocked.length} of ${achievements.length} unlocked in this career.',
              style: const TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ),
          for (final achievement in achievements)
            Card(
              color: kPanel,
              elevation: 0,
              margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(
                  unlocked.contains(achievement.id)
                      ? Icons.military_tech
                      : Icons.lock_outline,
                  color: unlocked.contains(achievement.id) ? kGold : Colors.white24,
                  size: 20,
                ),
                title: Text(
                  achievement.name,
                  style: TextStyle(
                    fontSize: 13,
                    color: unlocked.contains(achievement.id) ? Colors.white : Colors.white54,
                  ),
                ),
                subtitle: Text(achievement.description,
                    style: const TextStyle(fontSize: 11)),
              ),
            ),
          if (controller.state != null && controller.state!.legacy.historyBook.isNotEmpty)
            Panel(
              title: 'History book so far',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in controller.state!.legacy.historyBook.reversed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(line, style: const TextStyle(fontSize: 11.5)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
