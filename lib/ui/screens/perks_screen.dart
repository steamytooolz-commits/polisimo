import 'package:material_ui/material_ui.dart';

import '../../data/perks.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The skill tree. Perks cost points earned by winning things, and they change
/// which dilemmas and options appear.
class PerksScreen extends StatelessWidget {
  const PerksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Perks',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final persona = state.persona;
    final byBranch = <String, List<PerkDef>>{};
    for (final perk in perks) {
      byBranch.putIfAbsent(perk.branch, () => []).add(perk);
    }

    return PhoneScaffold(
      title: 'Perks',
      child: ListView(
        key: const Key('perks-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Skill points',
            trailing: '${persona.skillPoints} available',
            child: Text(
              'You earn a point every time you are promoted. A perk is permanent and changes the '
              'weeks that follow: new cards, better odds, different people at your door.',
              style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.45),
            ),
          ),
          for (final branch in byBranch.keys)
            Panel(
              title: branch,
              child: Column(
                children: [
                  for (final perk in byBranch[branch]!)
                    _PerkRow(
                      perk: perk,
                      owned: persona.perks.contains(perk.id),
                      available: persona.skillPoints > 0 &&
                          perk.requires.every((r) => persona.perks.contains(r)),
                      lockedReason: perk.requires.isEmpty
                          ? null
                          : 'Needs ${perk.requires.map((r) => perkById(r)?.name ?? r).join(', ')}',
                      onTake: () {
                        controller.act('learnPerk', {'perkId': perk.id});
                        showToast(context, 'Perk taken: ${perk.name}.');
                      },
                    ),
                ],
              ),
            ),
          Panel(
            title: 'How perks work',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Some cards only appear for certain perks. Some options get better, not just '
                  'bigger. Nothing is wasted: every point changes the shape of the career.',
                  style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.45),
                ),
                SizedBox(height: 6),
                Text(
                  'Points come from promotions: ward, mayor, parliament, ministry, leadership, the '
                  'presidency.',
                  style: TextStyle(fontSize: 11.5, color: Colors.white54, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PerkRow extends StatelessWidget {
  final PerkDef perk;
  final bool owned;
  final bool available;
  final String? lockedReason;
  final VoidCallback onTake;

  const _PerkRow({
    required this.perk,
    required this.owned,
    required this.available,
    required this.onTake,
    this.lockedReason,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  perk.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              Pill(
                text: owned ? 'taken' : (available ? 'available' : 'locked'),
                color: owned ? kMint : (available ? kGold : Colors.white38),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            perk.description,
            style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.35),
          ),
          const SizedBox(height: 2),
          Text(
            perk.effect,
            style: const TextStyle(fontSize: 11, color: Colors.white38, height: 1.35),
          ),
          if (lockedReason != null && !owned)
            Text(
              lockedReason!,
              style: const TextStyle(fontSize: 10.5, color: Colors.white30, height: 1.35),
            ),
          if (!owned) ...[
            const SizedBox(height: 6),
            SmallAction(
              'Take ${perk.name} (1 point)',
              filled: available,
              onPressed: available ? onTake : null,
            ),
          ],
        ],
      ),
    );
  }
}
