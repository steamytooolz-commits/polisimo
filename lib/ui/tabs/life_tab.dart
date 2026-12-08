import 'package:material_ui/material_ui.dart';

import '../../modules/persona/persona_state.dart';
import '../../modules/relationships/relationship_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

class LifeTab extends StatelessWidget {
  const LifeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) return const SizedBox.shrink();
    final p = state.persona;
    final rel = state.relationships;

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Panel(
          title: 'You',
          trailing: p.retired ? 'Retired' : (p.inPrison ? 'In prison' : p.office.title),
          child: Column(
            children: [
              StatBar(label: 'Charisma', value: p.charisma),
              StatBar(label: 'Intellect', value: p.intellect),
              StatBar(label: 'Integrity', value: p.integrity),
              StatBar(label: 'Ruthlessness', value: p.ruthlessness),
              StatBar(label: 'Health', value: p.health),
              StatBar(label: 'Mental health', value: p.mentalHealth),
              StatBar(label: 'Stress', value: p.stress, color: kCrimson),
              StatBar(label: 'Fame', value: p.fame, color: kGold),
              StatBar(label: 'Notoriety', value: p.notoriety, color: kCrimson),
              StatBar(label: 'Criminal record', value: p.criminalRecord, color: kCrimson),
              const Divider(),
              KeyValueRow('Cash', Fmt.money(p.cash)),
              KeyValueRow('Assets', Fmt.money(p.assets)),
              KeyValueRow('Weekly salary', Fmt.money(p.weeklySalary())),
              KeyValueRow('Influence', '${p.influence}'),
              KeyValueRow('Background', p.background),
              KeyValueRow('Region', p.region),
              if (p.traits.isNotEmpty) KeyValueRow('Traits', p.traits.join(', ')),
              if (p.skills.isNotEmpty)
                KeyValueRow(
                  'Skills',
                  p.skills.entries.map((e) => '${e.key} ${e.value}').join(' - '),
                ),
            ],
          ),
        ),
        Panel(
          title: 'Family and network',
          trailing: 'strength ${rel.networkStrength}',
          child: Column(
            children: [
              if (rel.marriageTension > 0) ...[
                StatBar(
                  label: 'Marriage tension',
                  value: rel.marriageTension,
                  color: kCrimson,
                ),
                const SizedBox(height: 4),
              ],
              if (rel.living.isEmpty) const EmptyNote('Nobody left.'),
              for (final npc in rel.living) _NpcTile(npc: npc),
            ],
          ),
        ),
        if (rel.familyScandal != null)
          Panel(
            title: 'Family trouble',
            child: Text(
              'Your household is caught up in "${rel.familyScandal}". The press will use it.',
              style: const TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
      ],
    );
  }
}

class _NpcTile extends StatelessWidget {
  final Npc npc;

  const _NpcTile({required this.npc});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kPanelHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${npc.name} - ${npc.role} (${npc.age})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Pill(
                text: npc.isHostile ? 'hostile' : 'loyalty ${npc.loyalty}',
                color: npc.isHostile ? kCrimson : Fmt.moodColor(npc.loyalty),
              ),
            ],
          ),
          if (!npc.isHostile) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: (npc.affection / 100).clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: const Color(0xFF262B39),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      npc.affection > 55 ? kMint : kGold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'affection ${npc.affection}',
                  style: const TextStyle(fontSize: 9.5, color: Colors.white38),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          ActionWrap([
            SmallAction(
              'Call',
              onPressed: () =>
                  controller.act('interact', {'npcId': npc.id, 'kind': 'call'}),
            ),
            SmallAction(
              'Gift \$500',
              onPressed: () =>
                  controller.act('interact', {'npcId': npc.id, 'kind': 'gift'}),
            ),
            SmallAction(
              'Favour (2 inf)',
              filled: true,
              onPressed: () =>
                  controller.act('interact', {'npcId': npc.id, 'kind': 'favour'}),
            ),
          ]),
        ],
      ),
    );
  }
}
