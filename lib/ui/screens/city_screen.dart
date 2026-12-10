import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The city below the map: five districts, their money, mood, police and crime,
/// and the dated changes that made them what they are.
class CityScreen extends StatelessWidget {
  const CityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'City',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final city = state.city;
    final conditions = state.conditions;

    return PhoneScaffold(
      title: city.name,
      child: ListView(
        key: const Key('city-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'The city now',
            trailing: 'mood ${city.averageMood}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rent across ${city.name} is at ${city.districts.isEmpty ? 100 : (city.districts.map((d) => d.rentIndex).reduce((a, b) => a + b) / city.districts.length).round()} '
                  'against a base of 100. Your own district colours every walk home.',
                  style: const TextStyle(fontSize: 12.5, height: 1.45),
                ),
                const SizedBox(height: 8),
                if (conditions.headline != null)
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: kCrimson.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: kCrimson.withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          conditions.headline!.title,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          conditions.headline!.text,
                          style: const TextStyle(fontSize: 11.5, height: 1.4, color: Colors.white70),
                        ),
                      ],
                    ),
                  )
                else
                  const EmptyNote('No national emergency this week. Enjoy it.'),
              ],
            ),
          ),
          for (final district in city.districts)
            Panel(
              title: district.name,
              trailing: '${district.moodLabel} · ${district.crimeLabel}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    district.character,
                    style: const TextStyle(fontSize: 12.5, height: 1.42),
                  ),
                  const SizedBox(height: 7),
                  StatsGrid(
                    minCellWidth: 86,
                    children: [
                      StatCell(label: 'Mood', value: '${district.mood}'),
                      StatCell(
                        label: 'Crime',
                        value: '${district.crimeRate}',
                        color: district.crimeRate > 55 ? kCrimson : null,
                      ),
                      StatCell(label: 'Police', value: '${district.policePresence}'),
                      StatCell(label: 'Rent', value: '${district.rentIndex}'),
                      StatCell(label: 'Workless', value: '${district.unemployment}%'),
                    ],
                  ),
                  if (district.gangNames.isNotEmpty) ...const [
                    SizedBox(height: 6),
                  ],
                  if (district.gangNames.isNotEmpty)
                    Text(
                      'Names on the street: ${district.gangNames.join(', ')}.',
                      style: const TextStyle(fontSize: 11.5, color: kGold, height: 1.4),
                    ),
                  const SizedBox(height: 6),
                  if (district.history.isEmpty)
                    const Text(
                      'No changes written down yet.',
                      style: TextStyle(fontSize: 11, color: Colors.white54),
                    )
                  else
                    for (final change in district.history.reversed.take(3))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${change.year}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: kGold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                change.text,
                                style: const TextStyle(fontSize: 11.5, height: 1.35),
                              ),
                            ),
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
}
