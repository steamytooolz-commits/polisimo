import 'package:material_ui/material_ui.dart';

import '../../data/activities.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';
import 'perks_screen.dart';

/// The player's own choices. Six tracks, real costs, outcomes that can fail.
class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Skills and activities',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final persona = state.persona;
    const tracks = [
      ('fitness', 'Body'),
      ('charm', 'Voice'),
      ('intellect', 'Mind'),
      ('craft', 'Hands'),
      ('street', 'Street'),
      ('faith', 'Faith'),
    ];
    final grouped = <String, List<ActivityDef>>{};
    for (final activity in activities) {
      grouped.putIfAbsent(activity.track, () => []).add(activity);
    }

    return PhoneScaffold(
      title: 'Skills and activities',
      actions: [
        IconButton(
          tooltip: 'Perks',
          icon: const Icon(Icons.workspace_premium_outlined),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PerksScreen()),
          ),
        ),
      ],
      child: ListView(
        key: const Key('activities-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Your own time',
            trailing: '${persona.skillPoints} perk points',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You can start these at any time. They cost money and weeks of evenings. '
                  'They can fail. At 25, 50 and 75 in a track you earn a perk point.',
                  style: const TextStyle(fontSize: 12, height: 1.45, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                for (final track in tracks)
                  StatBar(
                    label: track.$2,
                    value: persona.skill(track.$1),
                    color: track.$1 == 'faith' ? kGold : kSteel,
                  ),
              ],
            ),
          ),
          for (final track in tracks)
            Panel(
              title: track.$2,
              trailing: '${persona.skill(track.$1)}/100',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final activity in grouped[track.$1] ?? const <ActivityDef>[])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.name,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            activity.description,
                            style: const TextStyle(fontSize: 11.5, height: 1.38, color: Colors.white60),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            activity.costNote,
                            style: const TextStyle(fontSize: 10.5, color: kGold),
                          ),
                          const SizedBox(height: 4),
                          SmallAction(
                            'Start',
                            filled: true,
                            onPressed: () {
                              controller.act('doActivity', {'activityId': activity.id});
                              showToast(context, 'You started: ${activity.name}.');
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          Panel(
            title: 'Perks',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You have ${persona.skillPoints} point(s). Each track has three perks, in a chain.',
                  style: const TextStyle(fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 6),
                SmallAction(
                  'Open the perk trees',
                  filled: true,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PerksScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
