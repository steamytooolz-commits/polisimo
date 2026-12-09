import 'package:material_ui/material_ui.dart';

import '../../core/effects.dart';
import '../../modules/legislature/legislature_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';
import 'end_screen.dart';

/// One bill, start to finish: what it does, how the house is leaning, your vote,
/// and the result after a week of debate.
class BillScreen extends StatefulWidget {
  final String billId;

  const BillScreen({super.key, required this.billId});

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _WhipRow extends StatelessWidget {
  final String name;
  final String side;
  final bool canTrade;
  final VoidCallback onTrade;

  const _WhipRow({
    required this.name,
    required this.side,
    required this.canTrade,
    required this.onTrade,
  });

  @override
  Widget build(BuildContext context) {
    final forBill = side == 'for';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 12.5, height: 1.3),
            ),
          ),
          Pill(text: forBill ? 'for' : 'against', color: forBill ? kMint : kCrimson),
          if (canTrade) ...[
            const SizedBox(width: 6),
            SmallAction('Trade', onPressed: onTrade),
          ],
        ],
      ),
    );
  }
}

class _BillScreenState extends State<BillScreen> {
  void _vote(String vote, String label) {
    final controller = GameScope.read(context);
    controller.act('voteBill', {'billId': widget.billId, 'vote': vote});
    if (!mounted) return;
    setState(() {});
    showToast(context, 'You voted $label. The division is next week.');
  }

  Future<void> _trade(String billId, String personId) async {
    final offer = await showChoiceSheet<String>(
      context,
      title: 'What do you offer?',
      choices: const [
        Choice(value: 'favour', label: 'A favour (2 influence)', subtitle: 'You owe them one.'),
        Choice(value: 'cash', label: 'A payment (\$3,000)', subtitle: 'Deniable, probably.'),
        Choice(value: 'post', label: 'A post (4 influence)', subtitle: 'A paid seat on a board.'),
      ],
    );
    if (offer == null || !mounted) return;
    final controller = GameScope.read(context);
    controller.act('tradeVote', {'billId': billId, 'personId': personId, 'offer': offer});
    if (!mounted) return;
    setState(() {});
    showToast(context, 'The offer is on the table.');
  }

  void _advance() {
    final controller = GameScope.read(context);
    final ended = controller.advanceWeek();
    if (!mounted) return;
    setState(() {});
    if (ended) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EndScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    Bill? bill;
    if (state != null) {
      for (final b in state.legislature.bills) {
        if (b.id == widget.billId) bill = b;
      }
    }
    if (state == null || bill == null) {
      return const PhoneScaffold(
        title: 'Bill',
        child: Center(child: Text('That bill is no longer before the house.')),
      );
    }
    final current = bill;
    final threshold = state.legislature.totalSeats ~/ 2;
    final voteLabel = switch (current.playerVote) {
      1 => 'For',
      -1 => 'Against',
      0 => 'Abstain',
      _ => 'Not cast',
    };

    return PhoneScaffold(
      title: 'Order paper',
      bottomBar: current.resolved
          ? PrimaryButton('Back to politics', filled: false, onPressed: () => Navigator.of(context).pop())
          : PrimaryButton(
              'Advance a week to vote',
              icon: Icons.fast_forward,
              onPressed: _advance,
            ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Panel(
            title: 'The bill',
            trailing: current.category,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.3),
                ),
                const SizedBox(height: 4),
                Text(
                  current.summary,
                  style: const TextStyle(fontSize: 12.5, color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 6),
                KeyValueRow('Sponsor', current.sponsor),
                KeyValueRow('Your vote', voteLabel),
                if (current.clauses.isNotEmpty) ...[
                  const Divider(),
                  for (final clause in current.clauses)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        '- $clause',
                        style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.35),
                      ),
                    ),
                ],
                if (current.buriedClauses.isNotEmpty) ...[
                  const Divider(),
                  for (final clause in current.buriedClauses)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        'Buried: $clause',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: kCrimson,
                          height: 1.35,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          Panel(
            title: 'Division',
            trailing: current.resolved
                ? (current.passed ? 'passed' : 'defeated')
                : '${current.support} for / $threshold needed',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (current.support / state.legislature.totalSeats).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: const Color(0xFF262B39),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      current.support >= threshold ? kMint : kGold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (current.resolved)
                  Text(
                    current.passed
                        ? 'The bill passed with ${current.support} votes. It is now law.'
                        : 'The bill was defeated, ${current.support} to $threshold.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: current.passed ? kMint : kCrimson,
                    ),
                  )
                else ...[
                  const Text(
                    'Cast your vote, then let a week pass for the division.',
                    style: TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  ActionWrap([
                    SmallAction(
                      current.playerVote == 1 ? 'For (cast)' : 'Vote for',
                      filled: current.playerVote != 1,
                      onPressed: () => _vote('for', 'for'),
                    ),
                    SmallAction(
                      current.playerVote == -1 ? 'Against (cast)' : 'Vote against',
                      onPressed: () => _vote('against', 'against'),
                    ),
                    SmallAction(
                      'Abstain',
                      onPressed: () => _vote('abstain', 'to abstain'),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  ActionWrap([
                    SmallAction(
                      'Amend (3 inf)',
                      onPressed: () {
                        final result = controller.act('amendBill', {'billId': current.id});
                        if (!mounted) return;
                        setState(() {});
                        showToast(
                          context,
                          result.handled ? 'Amended in committee.' : 'Nothing to amend.',
                        );
                      },
                    ),
                    SmallAction(
                      'Whip (2 inf)',
                      onPressed: () {
                        final result = controller.act('whipVote', {'billId': current.id});
                        if (!mounted) return;
                        setState(() {});
                        showToast(
                          context,
                          result.handled ? 'The whips are counting.' : 'Nobody answered.',
                        );
                      },
                    ),
                  ]),
                ],
              ],
            ),
          ),
          Panel(
            title: 'Who is whipping what',
            trailing: '${current.whips.length} names',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (current.whips.isEmpty)
                  const EmptyNote('No named whips yet. The party machine is doing it quietly.')
                else
                  for (final entry in current.whips.entries)
                    _WhipRow(
                      name: state.people.byId(entry.key)?.name ?? entry.key,
                      side: entry.value,
                      canTrade: !current.resolved && entry.value == 'against',
                      onTrade: () => _trade(current.id, entry.key),
                    ),
                if (!current.resolved) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'A vote for a favour, a payment or a post. The person will remember which.',
                    style: TextStyle(fontSize: 11, color: Colors.white38, height: 1.35),
                  ),
                ],
              ],
            ),
          ),
          if (current.effects.isNotEmpty)
            Panel(
              title: 'What it changes',
              child: Column(
                children: [
                  for (final entry in current.effects.entries)
                    KeyValueRow(
                      EffectsApplier.label(entry.key),
                      '${entry.value > 0 ? "+" : ""}${entry.value}',
                      valueColor: entry.value >= 0 ? kMint : kCrimson,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
