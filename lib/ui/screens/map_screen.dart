import 'package:material_ui/material_ui.dart';

import '../../modules/map/map_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

Color partyColor(String partyId) => switch (partyId) {
      'unity' => kSteel,
      'labour' => kCrimson,
      'freedom' => kGold,
      'national' => const Color(0xFFB07AA1),
      'green' => kMint,
      _ => Colors.white54,
    };

/// The country as a map that changes hands. Regions open into wards, and every
/// ward keeps the year, the old holder and the reason it flipped.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Country map',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final map = state.map;
    final seats = map.seatsByParty;
    final total = map.wards.length;

    return PhoneScaffold(
      title: 'Country map',
      child: ListView(
        key: const Key('map-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'The country',
            trailing: '$total wards',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (total == 0)
                  const EmptyNote('The map is drawn at the first election.')
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final entry in seats.entries)
                        Pill(
                          text: '${state.parties.byId(entry.key)?.abbrev ?? entry.key} '
                              '${entry.value}',
                          color: partyColor(entry.key),
                        ),
                    ],
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Tap a region to read its wards and the history of every change.',
                  style: TextStyle(fontSize: 11.5, color: Colors.white54, height: 1.4),
                ),
              ],
            ),
          ),
          for (final region in map.regions)
            Panel(
              title: region.name,
              trailing: '${region.wards.length} wards',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Population ${_compact(region.population)} - median age '
                    '${region.medianAge} - ${region.urbanShare}% urban',
                    style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final entry in _regionSeats(region).entries)
                        Pill(
                          text: '${state.parties.byId(entry.key)?.abbrev ?? entry.key} '
                              '${entry.value}',
                          color: partyColor(entry.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CardTile(
                    title: 'Open ${region.name}',
                    subtitle: 'Wards, holders and the reasons they changed',
                    icon: Icons.map_outlined,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RegionScreen(regionId: region.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Panel(
            title: 'Recent changes',
            trailing: '${map.recentFlips.length}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (map.recentFlips.isEmpty)
                  const EmptyNote('Nothing has changed hands yet.')
                else
                  for (final flip in map.recentFlips)
                    _FlipRow(
                      flip: flip,
                      wardName: _wardName(map, flip),
                      partyName: (id) => state.parties.byId(id)?.abbrev ?? id,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, int> _regionSeats(MapRegion region) {
    final out = <String, int>{};
    for (final ward in region.wards) {
      out[ward.ownerPartyId] = (out[ward.ownerPartyId] ?? 0) + 1;
    }
    return out;
  }

  String _wardName(MapState map, MapFlip flip) {
    for (final ward in map.wards) {
      if (ward.history.contains(flip)) return ward.name;
    }
    return 'A ward';
  }

  static String _compact(int value) =>
      value >= 1000000 ? '${(value / 1000000).toStringAsFixed(1)}M' : '${(value / 1000).round()}k';
}

class RegionScreen extends StatelessWidget {
  final String regionId;

  const RegionScreen({super.key, required this.regionId});

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    MapRegion? region;
    if (state != null) {
      for (final r in state.map.regions) {
        if (r.id == regionId) region = r;
      }
    }
    if (state == null || region == null) {
      return const PhoneScaffold(
        title: 'Region',
        child: Center(child: Text('That region is not on the map.')),
      );
    }
    final current = region;
    return PhoneScaffold(
      title: current.name,
      child: ListView(
        key: const Key('region-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Region',
            trailing: '${current.wards.length} wards',
            child: Column(
              children: [
                KeyValueRow('Population', MapScreen._compact(current.population)),
                KeyValueRow('Median age', '${current.medianAge}'),
                KeyValueRow('Urban share', '${current.urbanShare}%'),
              ],
            ),
          ),
          for (final ward in current.wards)
            Panel(
              title: ward.name,
              trailing: state.parties.byId(ward.ownerPartyId)?.abbrev ?? ward.ownerPartyId,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Pill(
                        text: state.parties.byId(ward.ownerPartyId)?.name ?? ward.ownerPartyId,
                        color: partyColor(ward.ownerPartyId),
                      ),
                      Pill(text: 'margin ${ward.margin}', color: kGold),
                      Pill(text: 'turnout ${ward.turnout}%', color: kSteel),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Population ${MapScreen._compact(ward.population)} - median age '
                    '${ward.medianAge}',
                    style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
                  ),
                  if (ward.history.isNotEmpty) ...[
                    const Divider(),
                    for (final flip in ward.history.reversed.take(4))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          '${flip.year}: ${state.parties.byId(flip.fromPartyId)?.abbrev ?? flip.fromPartyId}'
                          ' to ${state.parties.byId(flip.toPartyId)?.abbrev ?? flip.toPartyId}'
                          ' - ${flip.reason}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white54,
                            height: 1.35,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FlipRow extends StatelessWidget {
  final MapFlip flip;
  final String wardName;
  final String Function(String) partyName;

  const _FlipRow({
    required this.flip,
    required this.wardName,
    required this.partyName,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$wardName, ${flip.year}',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Pill(
            text: '${partyName(flip.fromPartyId)} to ${partyName(flip.toPartyId)}',
            color: partyColor(flip.toPartyId),
          ),
          const SizedBox(height: 2),
          Text(
            flip.reason,
            style: const TextStyle(fontSize: 11, color: Colors.white54, height: 1.35),
          ),
        ],
      ),
    );
  }
}
