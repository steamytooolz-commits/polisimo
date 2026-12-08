import 'package:material_ui/material_ui.dart';

import '../../core/state/game_state.dart';
import '../../modules/persona/persona_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The election centre: everything about the seat, the campaign and the vote
/// on one thumb-reachable screen.
class ElectionScreen extends StatefulWidget {
  const ElectionScreen({super.key});

  @override
  State<ElectionScreen> createState() => _ElectionScreenState();
}

class _ElectionScreenState extends State<ElectionScreen> {
  bool _busy = false;

  void _campaign(String kind, String label, int cost) {
    final controller = GameScope.read(context);
    controller.act('campaign', {'kind': kind});
    if (!mounted) return;
    showToast(
      context,
      cost == 0 ? '$label done. Momentum up.' : '$label done for ${Fmt.money(cost)}.',
    );
  }

  void _holdElection() {
    final controller = GameScope.read(context);
    setState(() => _busy = true);
    controller.runElection();
    if (!mounted) return;
    setState(() => _busy = false);
    final state = controller.state;
    if (state == null) return;
    showToast(
      context,
      state.elections.lastWon
          ? 'You held the seat with ${state.elections.lastVoteShare.toStringAsFixed(1)}%.'
          : 'You lost the seat with ${state.elections.lastVoteShare.toStringAsFixed(1)}%.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final GameState? state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Election centre',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final elections = state.elections;
    final seat = elections.playerSeat;
    final held = elections.lastElectionYear > 0;

    return PhoneScaffold(
      title: 'Election centre',
      bottomBar: PrimaryButton(
        _busy ? 'Counting...' : 'Hold the general election',
        icon: Icons.how_to_vote,
        onPressed: _busy ? null : _holdElection,
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          if (held)
            Panel(
              title: 'Last result',
              trailing: '${elections.lastElectionYear}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    elections.lastWon
                        ? 'You held your seat with '
                            '${elections.lastVoteShare.toStringAsFixed(1)} percent.'
                        : 'You lost your seat with '
                            '${elections.lastVoteShare.toStringAsFixed(1)} percent.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: elections.lastWon ? kMint : kCrimson,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StatsGrid(
                    minCellWidth: 90,
                    children: [
                      StatCell(
                        label: 'Your share',
                        value: Fmt.pct(elections.lastVoteShare),
                        color: elections.lastWon ? kMint : kCrimson,
                      ),
                      StatCell(
                        label: 'Turnout',
                        value: Fmt.pct(elections.lastTurnout),
                      ),
                      StatCell(label: 'Party seats', value: '${elections.lastSeatsWon}'),
                      StatCell(
                        label: 'Largest party',
                        value: elections.lastLeadingPartyName ?? '--',
                        color: kGold,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Panel(
            title: 'Your seat',
            trailing: seat?.region,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (seat == null)
                  const EmptyNote('No constituency is assigned to this career.')
                else ...[
                  Text(
                    seat.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  KeyValueRow('On paper', '${seat.margin.toStringAsFixed(1)} points'),
                  KeyValueRow('Last turnout', '${seat.turnout}%'),
                  KeyValueRow('Incumbent', seat.incumbentPartyId.toUpperCase()),
                ],
                const SizedBox(height: 8),
                Text(
                  'You currently hold: ${state.persona.office.title}. '
                  'A general election is normally held in week 41 of an election year. '
                  'You can force one now to test the run.',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
                ),
              ],
            ),
          ),
          Panel(
            title: 'Campaign',
            trailing: 'momentum ${elections.campaignMomentum}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatBar(
                  label: 'Campaign momentum',
                  value: elections.campaignMomentum,
                  color: kGold,
                ),
                const SizedBox(height: 6),
                Text(
                  'Campaigning costs cash and energy. Momentum feeds directly into '
                  'your vote share, along with approval, fame and your record.',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
                ),
                const SizedBox(height: 10),
                ActionWrap([
                  SmallAction('Doorstep', onPressed: () => _campaign('doorstep', 'Doorstep', 0)),
                  SmallAction(
                    r'Rally $1.5k',
                    onPressed: () => _campaign('rally', 'Rally', 1500),
                  ),
                  SmallAction(
                    r'Ground game $3k',
                    filled: true,
                    onPressed: () => _campaign('ground', 'Ground game', 3000),
                  ),
                  SmallAction(
                    r'Billboards $6k',
                    onPressed: () => _campaign('air', 'Billboards', 6000),
                  ),
                ]),
              ],
            ),
          ),
          Panel(
            title: 'Election history',
            trailing: '${elections.history.length} votes',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (elections.history.isEmpty)
                  const EmptyNote('No elections fought yet. Hold one below.')
                else
                  for (final outcome in elections.history.reversed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              '${outcome.year} - ${outcome.partyName}',
                              style: const TextStyle(fontSize: 12.5, height: 1.3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${outcome.seatsWon} seats - ${outcome.voteShare.toStringAsFixed(1)}%',
                            style: const TextStyle(fontSize: 11.5, color: Colors.white60),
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
