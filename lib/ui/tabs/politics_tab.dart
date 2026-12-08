import 'package:material_ui/material_ui.dart';

import '../../modules/legislature/legislature_state.dart';
import '../../modules/persona/persona_state.dart';
import '../screens/bill_screen.dart';
import '../screens/campaign_screen.dart';
import '../screens/election_screen.dart';
import '../screens/office_screen.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

class PoliticsTab extends StatelessWidget {
  const PoliticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) return const SizedBox.shrink();
    final p = state.persona;
    final party = state.parties.playerParty;

    return ListView(
      key: const Key('politics-list'),
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Panel(
          title: 'Career',
          trailing: 'influence ${p.influence}',
          child: Column(
            children: [
              KeyValueRow('Office', p.office.title),
              if (p.termEndsYear > 0)
                KeyValueRow(
                  'Term ends',
                  '${p.termEndsYear}',
                  valueColor: state.year >= p.termEndsYear ? kCrimson : null,
                ),
              if (party != null) ...[
                KeyValueRow('Party', '${party.name} (${party.seats} seats)'),
                KeyValueRow('Party leader', party.leaderName ?? 'unknown'),
                StatBar(label: 'Standing in party', value: state.parties.standing),
                StatBar(
                  label: 'Ideological fit',
                  value: state.parties.ideologicalFit,
                  color: kSteel,
                ),
                StatBar(
                  label: 'Primary support',
                  value: state.parties.primarySupport,
                  color: kGold,
                ),
                KeyValueRow('Party discipline', '${state.parties.discipline}'),
              ],
              const SizedBox(height: 8),
              ActionWrap([
                SmallAction('Toe the line', onPressed: () => controller.act('toeLine')),
                SmallAction(
                  'Leadership bid',
                  filled: true,
                  onPressed: () => controller.act('leadershipBid'),
                ),
                SmallAction(
                  'Negotiate a deal',
                  onPressed: () => _showNegotiation(context),
                ),
              ]),
            ],
          ),
        ),
        Panel(
          title: 'Campaign and office',
          trailing: state.campaign.active ? 'campaign live' : state.campaign.stageLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.campaign.active
                    ? 'Polling ${state.campaign.polling.toStringAsFixed(1)}% '
                        '(+/- ${state.campaign.marginOfError.toStringAsFixed(1)}), '
                        '${state.campaign.weeksLeft} weeks left.'
                    : 'No campaign running. Enter a race at any rung you qualify for.',
                style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                'Open the campaign room',
                filled: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CampaignScreen()),
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                'Your office: ${p.office.title}',
                filled: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const OfficeScreen()),
                ),
              ),
            ],
          ),
        ),
        Panel(
          title: 'Election',
          trailing: state.elections.lastElectionYear == 0
              ? 'no vote yet'
              : 'last ${state.elections.lastElectionYear}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Seat: ${state.elections.playerSeat?.name ?? "none"} - '
                'last share ${state.elections.lastVoteShare.toStringAsFixed(1)}%.',
                style: const TextStyle(fontSize: 12.5, height: 1.4),
              ),
              const SizedBox(height: 4),
              Text(
                state.clock.isCampaignSeason
                    ? 'It is campaign season. Momentum is ${state.elections.campaignMomentum}.'
                    : 'Campaigning can start whenever you like; the count happens in the '
                        'election centre.',
                style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                'Open the election centre',
                filled: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ElectionScreen()),
                ),
              ),
            ],
          ),
        ),
        if (party != null)
          Panel(
            title: 'Factions in your party',
            child: Column(
              children: [
                for (final faction in party.factions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                '${faction.name} (${faction.size}%)',
                                style: const TextStyle(fontSize: 12.5, height: 1.3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${faction.loyalty}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Fmt.moodColor(faction.loyalty),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: (faction.loyalty / 100).clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: const Color(0xFF262B39),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Fmt.moodColor(faction.loyalty),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SmallAction(
                          'Woo faction (2 inf)',
                          onPressed: () =>
                              controller.act('wooFaction', {'factionId': faction.id}),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        Panel(
          title: 'Order paper',
          trailing: '${state.legislature.billsPassed} passed',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.legislature.pending.isEmpty)
                const EmptyNote('No bills waiting. One arrives every few weeks.'),
              for (final bill in state.legislature.pending)
                _BillTile(bill: bill, totalSeats: state.legislature.totalSeats),
              if (state.legislature.bills.where((b) => b.resolved).isNotEmpty) ...[
                const Divider(),
                for (final bill in state.legislature.bills
                    .where((b) => b.resolved)
                    .toList()
                    .reversed
                    .take(3))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          bill.passed ? Icons.check_circle : Icons.cancel,
                          size: 13,
                          color: bill.passed ? kMint : kCrimson,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            bill.title,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white60,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (state.patronage.appointments.isNotEmpty)
          Panel(
            title: 'Appointments',
            trailing: 'cronyism ${state.patronage.cronyism}',
            child: Column(
              children: [
                for (final appointment in state.patronage.appointments)
                  KeyValueRow(
                    appointment.title,
                    '${appointment.holderName}'
                    '${appointment.filled ? " (comp ${appointment.competence}, loy ${appointment.loyalty})" : ""}',
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BillTile extends StatelessWidget {
  final Bill bill;
  final int totalSeats;

  const _BillTile({required this.bill, required this.totalSeats});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final threshold = totalSeats ~/ 2;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => BillScreen(billId: bill.id)),
      ),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: kPanelHigh,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bill.title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.3),
            ),
            const SizedBox(height: 2),
            Text(
              bill.summary,
              style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.35),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: (bill.support / totalSeats).clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: const Color(0xFF262B39),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      bill.support >= threshold ? kMint : kGold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${bill.support} / $threshold',
                  style: const TextStyle(fontSize: 10.5, color: Colors.white54),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Tap to read, vote and whip',
              style: TextStyle(
                fontSize: 10.5,
                color: kGold.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 4),
            ActionWrap([
              SmallAction(
                'Vote for',
                filled: bill.playerVote != 1,
                onPressed: () =>
                    controller.act('voteBill', {'billId': bill.id, 'vote': 'for'}),
              ),
              SmallAction(
                'Vote against',
                onPressed: () =>
                    controller.act('voteBill', {'billId': bill.id, 'vote': 'against'}),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

Future<void> _showNegotiation(BuildContext context) async {
  final controller = GameScope.read(context);
  var ask = 'vote';
  var give = 'influence';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: kPanel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: StatefulBuilder(
          builder: (context, setLocal) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                children: [
                  const Text(
                    'NEGOTIATE',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                      color: kGold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Leverage comes from charisma, deal-making skill, intelligence files and '
                    'personal networks. Fail and it costs you standing.',
                    style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  const Text('You are asking for', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  ActionWrap([
                    for (final option in const [
                      ('vote', 'A vote on the floor'),
                      ('funds', 'A donation'),
                      ('nomination', 'A nomination'),
                    ])
                      SmallAction(
                        option.$2,
                        filled: ask == option.$1,
                        onPressed: () => setLocal(() => ask = option.$1),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  const Text('What you give', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  ActionWrap([
                    for (final option in const [
                      ('influence', 'Two influence'),
                      ('cash', '\$1,500'),
                      ('promise', 'A policy promise'),
                    ])
                      SmallAction(
                        option.$2,
                        filled: give == option.$1,
                        onPressed: () => setLocal(() => give = option.$1),
                      ),
                  ]),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    'Strike the deal',
                    onPressed: () {
                      final result =
                          controller.act('negotiate', {'ask': ask, 'give': give});
                      Navigator.of(sheetContext).pop();
                      showToast(
                        context,
                        result.handled
                            ? 'You put the offer on the table.'
                            : 'Nobody would take the meeting.',
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  PrimaryButton(
                    'Walk away',
                    filled: false,
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
