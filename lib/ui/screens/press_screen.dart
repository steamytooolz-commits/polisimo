import 'package:material_ui/material_ui.dart';

import '../../modules/press/press_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The long record: every headline about the player, kept by year.
class PressScreen extends StatefulWidget {
  const PressScreen({super.key});

  @override
  State<PressScreen> createState() => _PressScreenState();
}

class _PressScreenState extends State<PressScreen> {
  String _tag = 'all';

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Press archive',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final press = state.press;
    final arc = press.openArc;
    final items = press.recent.where((p) => _tag == 'all' || p.tag == _tag).toList();

    return PhoneScaffold(
      title: 'Press archive',
      child: ListView(
        key: const Key('press-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'The record',
            trailing: '${press.archive.length} headlines',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${press.years.length} years of coverage. ${press.friendlyCount} kind, '
                  '${press.hostileCount} hostile. The archive is written as you play.',
                  style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                ),
                const SizedBox(height: 8),
                ActionWrap([
                  for (final tag in const ['all', 'career', 'scandal', 'life'])
                    SmallAction(
                      tag == 'all' ? 'All' : tag[0].toUpperCase() + tag.substring(1),
                      filled: _tag == tag,
                      onPressed: () => setState(() => _tag = tag),
                    ),
                ]),
              ],
            ),
          ),
          if (arc != null)
            Panel(
              title: 'Open scandal',
              trailing: arc.stageLabel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    arc.title,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 6),
                  StatBar(
                    label: 'Weeks open',
                    value: (arc.weeksOpen * 100 / 8).round().clamp(0, 100),
                    caption: '${arc.weeksOpen}/8',
                    color: kCrimson,
                  ),
                  Text(
                    'Stage ${arc.stage} of 4. When it ends it either clears you or leaves a mark.',
                    style: const TextStyle(fontSize: 11, color: Colors.white54, height: 1.35),
                  ),
                ],
              ),
            ),
          if (press.memoir.isNotEmpty)
            Panel(
              title: 'The rival memoir',
              trailing: press.memoirAuthor ?? '',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    press.memoirTitle ?? 'Memoir',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Written after the record closed. Open the career summary to read it in full.',
                    style: const TextStyle(fontSize: 11.5, color: Colors.white54, height: 1.35),
                  ),
                ],
              ),
            ),
          for (final year in press.years.reversed) ...[
            if (items.any((p) => p.year == year)) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                child: Text(
                  '$year',
                  style: const TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                    color: kGold,
                  ),
                ),
              ),
              for (final item in items.where((p) => p.year == year))
                _HeadlineRow(item: item),
            ],
          ],
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyNote('No headlines in this filter yet. Play a few years.'),
            ),
        ],
      ),
    );
  }
}

class _HeadlineRow extends StatelessWidget {
  final PressItem item;

  const _HeadlineRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.positive ? kMint : (item.negative ? kCrimson : Colors.white60);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: kPanel,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.headline,
              style: TextStyle(fontSize: 12.5, height: 1.35, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              '${item.outlet} - week ${item.week}, ${item.year}',
              style: const TextStyle(fontSize: 10, color: Colors.white38),
            ),
          ],
        ),
      ),
    );
  }
}
