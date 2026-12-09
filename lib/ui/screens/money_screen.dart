import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// Money, debt and the roof over your head.
class MoneyScreen extends StatelessWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GameScope.of(context).state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Money',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final life = state.life;
    final p = state.persona;
    final children = life.children.where((c) => c.age(state.year) < 18).length;
    final yearly = life.employed ? life.salary : (life.age(state.year) >= 65 ? 14000 : 6000);

    return PhoneScaffold(
      title: 'Money and home',
      child: ListView(
        key: const Key('money-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'The balance',
            trailing: life.debt > 0 ? 'in debt' : 'clear',
            child: Column(
              children: [
                KeyValueRow('Cash', Fmt.money(p.cash), valueColor: p.cash < 0 ? kCrimson : kMint),
                KeyValueRow('Debt', Fmt.money(life.debt), valueColor: life.debt > 0 ? kCrimson : null),
                KeyValueRow('Assets', Fmt.money(p.assets)),
                KeyValueRow('Yearly income', Fmt.money(yearly)),
                KeyValueRow('Home', life.home),
                KeyValueRow('Dependants', '$children'),
              ],
            ),
          ),
          Panel(
            title: 'What things cost',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Each year takes living costs, housing and the interest on any debt. '
                  'A year in debt is a year of lower happiness.',
                  style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                ),
                const SizedBox(height: 8),
                KeyValueRow('Housing', life.home == 'mortgage' ? 'mortgage' : 'rent or upkeep'),
                KeyValueRow('Debt interest', '5% a year'),
                if (life.debt > 40000)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'The debt is large enough to affect your health and your choices.',
                      style: TextStyle(fontSize: 11.5, color: kCrimson, height: 1.35),
                    ),
                  ),
              ],
            ),
          ),
          Panel(
            title: 'Things you own',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (life.flags.isEmpty) const EmptyNote('Nothing worth listing yet.'),
                for (final flag in life.flags)
                  KeyValueRow(flag, 'owned'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
