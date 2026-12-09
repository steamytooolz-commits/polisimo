import 'package:material_ui/material_ui.dart';

import '../../core/state/game_state.dart';
import '../../modules/persona/persona_state.dart';
import '../screens/election_screen.dart';
import '../screens/end_screen.dart';
import '../screens/map_screen.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

class WorldTab extends StatelessWidget {
  const WorldTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) return const SizedBox.shrink();
    final eco = state.economy;
    final media = state.media;
    final security = state.security;

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Panel(
          title: 'Economy',
          trailing: eco.inRecession ? 'RECESSION' : (eco.boom ? 'BOOM' : 'steady'),
          child: Column(
            children: [
              StatsGrid(
                minCellWidth: 78,
                children: [
                  StatCell(
                    label: 'Growth',
                    value: Fmt.pct(eco.growth),
                    color: eco.growth >= 0 ? kMint : kCrimson,
                  ),
                  StatCell(label: 'Inflation', value: Fmt.pct(eco.inflation)),
                  StatCell(label: 'Unemp.', value: Fmt.pct(eco.unemployment)),
                  StatCell(label: 'Debt', value: Fmt.pct(eco.debt, 0)),
                  StatCell(label: 'Tax', value: Fmt.pct(eco.taxRate, 0)),
                  StatCell(label: 'Spending', value: Fmt.pct(eco.spending, 0)),
                  StatCell(label: 'Rate', value: Fmt.pct(eco.interestRate)),
                  StatCell(
                    label: 'Mood',
                    value: eco.publicMood.toStringAsFixed(2),
                    color: eco.publicMood > 0 ? kMint : kCrimson,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 34,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final value in eco.growthHistory.takeLast(30))
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          height: (value.abs() * 4 + 3).clamp(3, 34).toDouble(),
                          decoration: BoxDecoration(
                            color: value >= 0 ? kMint.withValues(alpha: 0.7) : kCrimson,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Growth, last 30 recorded quarters. Bars below zero are contractions.',
                style: TextStyle(fontSize: 9.5, color: Colors.white38, height: 1.3),
              ),
            ],
          ),
        ),
        Panel(
          title: 'Country map',
          trailing: '${state.map.wards.length} wards',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Regions and wards change hands across the decades. Every change keeps '
                'the year and the reason.',
                style: TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
              ),
              const SizedBox(height: 8),
              CardTile(
                title: 'Open the living map',
                subtitle: 'Holders, margins and the history of every flip',
                icon: Icons.public,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MapScreen()),
                ),
              ),
            ],
          ),
        ),
        Panel(
          title: 'Press',
          trailing: 'relations ${media.pressRelations}',
          child: Column(
            children: [
              if (media.lastHeadline != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    media.lastHeadline!.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: kGold,
                      letterSpacing: 0.6,
                      height: 1.35,
                    ),
                  ),
                ),
              StatBar(label: 'Press relations', value: media.pressRelations),
              StatBar(label: 'Scandal pressure', value: media.scandalPressure, color: kCrimson),
              KeyValueRow('Social following', '${media.socialFollowing}'),
              if (media.openScandals.isNotEmpty) ...[
                const Divider(),
                for (final scandal in media.openScandals)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber, size: 13, color: kCrimson),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            scandal.title,
                            style: const TextStyle(fontSize: 11.5, height: 1.3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'sev ${scandal.severity}',
                          style: const TextStyle(fontSize: 10, color: Colors.white38),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              ActionWrap([
                SmallAction(
                  'Call an editor (2 inf)',
                  onPressed: () => controller.act('callEditor'),
                ),
                SmallAction(
                  'Issue a statement',
                  onPressed: () => controller.act('issueStatement'),
                ),
                SmallAction('Deny everything', onPressed: () => controller.act('deny')),
              ]),
            ],
          ),
        ),
        Panel(
          title: 'Security',
          trailing: security.active.isEmpty ? 'calm' : '${security.active.length} crises',
          child: Column(
            children: [
              StatBar(label: 'Unrest', value: security.unrest, color: kCrimson),
              StatBar(label: 'Public safety', value: security.publicSafety),
              KeyValueRow('Terror threat', '${security.terrorThreat}'),
              KeyValueRow('Assassination risk', '${security.assassinationRisk}'),
              KeyValueRow('Coup risk', '${security.coupRisk}'),
              for (final crisis in security.active)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${crisis.title} (${crisis.kind}, severity ${crisis.severity})',
                    style: const TextStyle(fontSize: 11.5, color: kCrimson, height: 1.3),
                  ),
                ),
              const SizedBox(height: 8),
              ActionWrap([
                SmallAction(
                  'Deploy police (2k)',
                  onPressed: () => controller.act('deployPolice'),
                ),
                SmallAction(
                  'Negotiate with the crowd',
                  filled: true,
                  onPressed: () => controller.act('negotiateCrisis'),
                ),
              ]),
            ],
          ),
        ),
        Panel(
          title: 'The world',
          trailing: 'standing ${state.diplomacy.reputation}',
          child: Column(
            children: [
              for (final country in state.diplomacy.countries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              '${country.name}'
                              '${country.atWar ? " (AT WAR)" : country.sanctioned ? " (sanctioned)" : ""}',
                              style: const TextStyle(fontSize: 12.5, height: 1.3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${country.relation}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: country.relation > 20
                                  ? kMint
                                  : (country.relation > -30 ? kGold : kCrimson),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      LinearProgressIndicator(
                        value: ((country.relation + 100) / 200).clamp(0.0, 1.0),
                        minHeight: 4,
                        backgroundColor: const Color(0xFF262B39),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          country.relation > 20
                              ? kMint
                              : (country.relation > -30 ? kGold : kCrimson),
                        ),
                      ),
                      if (country.id != 'military' || country.sanctioned) ...[
                        const SizedBox(height: 6),
                        ActionWrap([
                          if (country.id != 'military')
                            SmallAction(
                              'Summit',
                              onPressed: () => controller.act(
                                'summitHeld',
                                {'countryId': country.id, 'gain': 6},
                              ),
                            ),
                          if (country.sanctioned)
                            SmallAction(
                              'Lift sanctions',
                              onPressed: () => controller.act(
                                'liftSanctions',
                                {'countryId': country.id},
                              ),
                            ),
                        ]),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        Panel(
          title: 'Intelligence',
          trailing: 'assets ${state.intelligence.assets}',
          child: Column(
            children: [
              StatBar(label: 'Exposure', value: state.intelligence.exposure, color: kCrimson),
              StatBar(
                label: 'Counter-intelligence',
                value: state.intelligence.counterIntel,
              ),
              KeyValueRow('Files held', '${state.intelligence.files.length}'),
              for (final file in state.intelligence.unused.take(4))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${file.target}: ${file.subject} (sev ${file.severity})',
                        style: const TextStyle(fontSize: 11.5, height: 1.3),
                      ),
                      const SizedBox(height: 4),
                      SmallAction(
                        'Use file',
                        onPressed: () =>
                            controller.act('useIntelFile', {'fileId': file.id}),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              ActionWrap([
                SmallAction(
                  'Recruit asset (6k)',
                  onPressed: () => controller.act('recruitSpy'),
                ),
                SmallAction(
                  'Sweep office (2.5k)',
                  onPressed: () => controller.act('sweepOffice'),
                ),
              ]),
            ],
          ),
        ),
        Panel(
          title: 'Law and money under the table',
          trailing: state.corruption.investigationStage,
          child: Column(
            children: [
              StatBar(label: 'Suspicion', value: state.corruption.suspicion, color: kCrimson),
              KeyValueRow('Evidence', '${state.corruption.evidence}'),
              KeyValueRow('Slush fund', Fmt.money(state.corruption.slushFund)),
              KeyValueRow('Envelopes taken', '${state.corruption.ledgers.length}'),
              const SizedBox(height: 8),
              ActionWrap([
                SmallAction(
                  'Pay lawyers (20k)',
                  onPressed: () => controller.act('settleCase'),
                ),
                SmallAction(
                  'Launder the fund',
                  onPressed: () => controller.act('launder'),
                ),
              ]),
            ],
          ),
        ),
        _SystemsPanel(state: state),
      ],
    );
  }
}

/// All fifteen modules on one screen. Modules with a full screen say so; the
/// rest expose their live numbers here so nothing is invisible.
class _SystemsPanel extends StatelessWidget {
  final GameState state;

  const _SystemsPanel({required this.state});

  @override
  Widget build(BuildContext context) {
    final rows = _summaries(state);
    return Panel(
      title: 'All ${rows.length} systems',
      trailing: 'live module state',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Working systems are interactive in the Life, Politics and World tabs, '
            'the election centre and the order paper. Every other module still reports '
            'its numbers here.',
            style: TextStyle(fontSize: 11, color: Colors.white54, height: 1.4),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 12),
            _SystemRow(summary: rows[i]),
          ],
        ],
      ),
    );
  }

  List<_SystemSummary> _summaries(GameState state) {
    final p = state.persona;
    final e = state.elections;
    final l = state.legislature;
    return [
      _SystemSummary(
        'Calendar',
        'Week ${state.week} of ${state.year} - ${state.clock.seasonName(state.age)}',
        status: 'drives every tick',
      ),
      _SystemSummary(
        'Persona',
        'Age ${state.age}, ${p.office.title}, health ${p.health}, approval ${p.approval}',
        status: 'interactive in Life',
      ),
      _SystemSummary(
        'Relationships',
        '${state.relationships.living.length} people, network strength '
        '${state.relationships.networkStrength}',
        status: 'interactive in Life',
      ),
      _SystemSummary(
        'Parties',
        '${state.parties.playerParty?.name ?? "Independent"} - standing '
        '${state.parties.standing}, discipline ${state.parties.discipline}',
        status: 'interactive in Politics',
      ),
      _SystemSummary(
        'Elections',
        'Last share ${e.lastVoteShare.toStringAsFixed(1)}%, momentum '
        '${e.campaignMomentum}',
        status: 'election centre',
        action: 'Open',
        onTap: (context) => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ElectionScreen()),
        ),
      ),
      _SystemSummary(
        'Legislature',
        '${l.pending.length} pending, ${l.billsPassed} passed, gridlock ${l.gridlock}',
        status: 'order paper',
      ),
      _SystemSummary(
        'Map',
        '${state.map.wards.length} wards, ${state.map.recentFlips.length} recent changes',
        status: 'interactive in World',
        action: 'Open',
        onTap: (context) => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MapScreen()),
        ),
      ),
      _SystemSummary(
        'Economy',
        'Growth ${Fmt.pct(state.economy.growth)}, inflation '
        '${Fmt.pct(state.economy.inflation)}',
        status: 'reports above',
      ),
      _SystemSummary(
        'Media',
        'Press relations ${state.media.pressRelations}, '
        '${state.media.openScandals.length} open scandals',
        status: 'interactive in World',
      ),
      _SystemSummary(
        'Corruption',
        'Suspicion ${state.corruption.suspicion}, evidence ${state.corruption.evidence}',
        status: 'interactive in World',
      ),
      _SystemSummary(
        'Security',
        'Unrest ${state.security.unrest}, safety ${state.security.publicSafety}, '
        '${state.security.active.length} crises',
        status: 'interactive in World',
      ),
      _SystemSummary(
        'Diplomacy',
        'World standing ${state.diplomacy.reputation}, '
        '${state.diplomacy.countries.length} relationships',
        status: 'interactive in World',
      ),
      _SystemSummary(
        'Intelligence',
        '${state.intelligence.files.length} files, exposure ${state.intelligence.exposure}',
        status: 'interactive in World',
      ),
      _SystemSummary(
        'Patronage',
        '${state.patronage.appointments.length} appointments, cronyism '
        '${state.patronage.cronyism}',
        status: 'interactive in Politics',
      ),
      _SystemSummary(
        'Negotiation',
        'Leverage from charisma, deal-making, files and network',
        status: 'interactive in Politics',
      ),
      _SystemSummary(
        'Legacy',
        'Score ${state.legacy.score}, ${state.legacy.electionsWon}/'
        '${state.legacy.electionsFought} elections, ${state.legacy.billsPassed} bills',
        status: 'career summary',
        action: 'Read',
        onTap: (context) => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EndScreen()),
        ),
      ),
    ];
  }
}

class _SystemSummary {
  final String name;
  final String detail;
  final String status;
  final String? action;
  final void Function(BuildContext)? onTap;

  const _SystemSummary(
    this.name,
    this.detail, {
    required this.status,
    this.action,
    this.onTap,
  });
}

class _SystemRow extends StatelessWidget {
  final _SystemSummary summary;

  const _SystemRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                summary.name,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                summary.detail,
                style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.35),
              ),
              const SizedBox(height: 3),
              Pill(text: summary.status, color: kSteel),
            ],
          ),
        ),
        if (summary.onTap != null) ...[
          const SizedBox(width: 8),
          SmallAction(summary.action!, onPressed: () => summary.onTap!(context)),
        ],
      ],
    );
  }
}

extension on List<double> {
  Iterable<double> takeLast(int count) =>
      length <= count ? this : sublist(length - count);
}
