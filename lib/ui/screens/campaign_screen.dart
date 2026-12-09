import 'package:material_ui/material_ui.dart';

import '../../modules/campaign/campaign_state.dart';
import '../../modules/offices/office_state.dart';
import '../../modules/persona/persona_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The campaign room: polling with a real margin, the map, the events and the
/// ward by ward breakdown of the last result.
class CampaignScreen extends StatelessWidget {
  const CampaignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Campaign',
        child: Center(child: Text('No career loaded.')),
      );
    }
    final campaign = state.campaign;
    final weeks = campaign.weeksLeft;

    return PhoneScaffold(
      title: 'Campaign room',
      child: ListView(
        key: const Key('campaign-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          if (campaign.active) ...[
            Panel(
              title: 'The campaign',
              trailing: campaign.stageLabel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatsGrid(
                    minCellWidth: 92,
                    children: [
                      StatCell(
                        label: 'Polling',
                        value: '${campaign.polling.toStringAsFixed(1)}%',
                        color: kGold,
                      ),
                      StatCell(
                        label: 'Margin',
                        value: '+/- ${campaign.marginOfError.toStringAsFixed(1)}',
                      ),
                      StatCell(label: 'Weeks left', value: '$weeks'),
                      StatCell(
                        label: 'Momentum',
                        value: '${campaign.momentum}',
                        color: Fmt.moodColor(campaign.momentum),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _trailSummary(campaign),
                    style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  ActionWrap([
                    SmallAction(
                      'Ground game (\$3k)',
                      filled: true,
                      onPressed: () {
                        controller.act('campaignSpend', {'kind': 'ground'});
                        showToast(context, 'The volunteers have their lists.');
                      },
                    ),
                    SmallAction(
                      'Air war (\$6k)',
                      onPressed: () {
                        controller.act('campaignSpend', {'kind': 'air'});
                        showToast(context, 'Your face is on the buses.');
                      },
                    ),
                    SmallAction(
                      'Go negative',
                      onPressed: () {
                        controller.act('campaignSpend', {'kind': 'negative'});
                        showToast(context, 'The ad is on air. It will be remembered.');
                      },
                    ),
                    SmallAction(
                      'Offer a coalition',
                      onPressed: () {
                        controller.act('campaignSpend', {'kind': 'coalition'});
                        showToast(context, 'You floated the idea in public.');
                      },
                    ),
                  ]),
                ],
              ),
            ),
            if (campaign.opponents.isNotEmpty)
              Panel(
                title: 'Rival moves',
                trailing: '${campaign.opponents.length} machines',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final rival in campaign.opponents)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    rival.name,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                Pill(
                                  text: rival.negative ? 'negative' : '\$${rival.spend ~/ 1000}k spent',
                                  color: rival.negative ? kCrimson : kGold,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rival.lastMove,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white54,
                                height: 1.35,
                              ),
                            ),
                            if (rival.targetWardIds.isNotEmpty)
                              Text(
                                'Targeting ${rival.targetWardIds.map((id) => _wardName(campaign, id)).join(', ')}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.white38,
                                  height: 1.35,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            if (campaign.events.isNotEmpty)
              Panel(
                title: 'On the trail',
                child: Column(
                  children: [
                    for (final event in campaign.events.reversed.take(6))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Pill(
                              text: 'W${event.week}',
                              color: event.impact >= 0 ? kMint : kCrimson,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                event.headline,
                                style: const TextStyle(fontSize: 12, height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ] else ...[
            Panel(
              title: 'Enter a race',
              trailing: state.persona.office.title,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Every rung has its own requirements and its own job. A campaign runs for '
                    'weeks, not one tap.',
                    style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  for (final rung in _rungs(context))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  rung.title,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Pill(
                                text: rung.met ? 'ready' : 'locked',
                                color: rung.met ? kMint : Colors.white38,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${rung.requirement} - ${rung.unique}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white54,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SmallAction(
                            'Stand for ${rung.title}',
                            onPressed: rung.met
                                ? () {
                                    controller.act(
                                      'startCampaign',
                                      {'office': rung.id},
                                    );
                                    showToast(context, 'Papers filed for ${rung.title}.');
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (campaign.hungParliament)
            Panel(
              title: 'Hung parliament',
              trailing: 'talk or lose it',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No bloc has a majority. Pick a partner. The closer their ideology, the better '
                    'the odds. A failed deal hands the government to the other side.',
                    style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  ActionWrap([
                    for (final party in state.parties.parties)
                      if (party.id != state.parties.playerPartyId)
                        SmallAction(
                          party.abbrev,
                          onPressed: () {
                            controller.act('formCoalition', {'partyId': party.id});
                            showToast(context, 'You put the offer to ${party.name}.');
                          },
                        ),
                  ]),
                ],
              ),
            ),
          if (campaign.lastWards.isNotEmpty)
            Panel(
              title: 'Last result',
              trailing: campaign.lastWon ? 'won' : 'lost',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${campaign.wardsWon} of ${campaign.lastWards.length} wards. '
                    'Your share in your own ward: ${campaign.lastShare.toStringAsFixed(1)}%.',
                    style: const TextStyle(fontSize: 12.5, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  for (final ward in campaign.lastWards)
                    _WardRow(ward: ward, playerPartyId: state.parties.playerPartyId),
                ],
              ),
            ),
          if (campaign.lastSeatsByParty.isNotEmpty)
            Panel(
              title: 'Seats by party',
              child: Column(
                children: [
                  for (final entry in campaign.lastSeatsByParty.entries)
                    KeyValueRow(
                      state.parties.byId(entry.key)?.name ?? entry.key,
                      '${entry.value} wards',
                      valueColor: entry.key == state.parties.playerPartyId ? kGold : null,
                    ),
                ],
              ),
            ),
          if (!campaign.active && campaign.lastWards.isEmpty)
            const Panel(
              title: 'No campaign yet',
              child: Text(
                'Stand for something. The calendar starts a campaign for you in an election year, '
                'but you can call one now.',
                style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }

  String _wardName(CampaignState campaign, String id) {
    for (final ward in campaign.wards) {
      if (ward.id == id) return ward.name;
    }
    return id;
  }

  String _trailSummary(CampaignState campaign) {
    final parts = <String>['Fighting for ${campaign.office}'];
    if (campaign.groundSpend > 0) parts.add('ground game');
    if (campaign.airSpend > 0) parts.add('air war');
    if (campaign.negative) parts.add('negative ads');
    if (campaign.endorsements.isNotEmpty) {
      parts.add('${campaign.endorsements.length} endorsements');
    }
    return '${parts.join(', ')}.';
  }

  List<OfficeRung> _rungs(BuildContext context) {
    final state = GameScope.of(context).state!;
    final persona = state.persona;
    final standing = state.parties.standing;
    return [
      OfficeRung('councillor', 'Ward councillor', 'Standing 15',
          'Win a ward, hold it four years', standing >= 15),
      OfficeRung(
          'mayor',
          'Mayor',
          'A council seat, standing 30',
          'City budget and services',
          persona.office.rank >= Office.councillor.rank && standing >= 30),
      OfficeRung('mp', 'MP', 'Standing 25, fame 8', 'Casework and local favours',
          standing >= 25 && persona.fame >= 8),
      OfficeRung(
          'minister',
          'Minister',
          'A seat, standing 45',
          'A department with targets and blame',
          persona.office.rank >= Office.mp.rank && standing >= 45),
      OfficeRung('president', 'President', 'Lead the party', 'Cabinet and crises',
          state.parties.isLeader && persona.office.rank >= Office.mp.rank),
    ];
  }
}

class _WardRow extends StatelessWidget {
  final WardResult ward;
  final String playerPartyId;

  const _WardRow({required this.ward, required this.playerPartyId});

  @override
  Widget build(BuildContext context) {
    final mine = ward.winnerPartyId == playerPartyId;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ward.name,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${ward.share.toStringAsFixed(1)}%',
                style: TextStyle(fontSize: 12, color: mine ? kMint : kCrimson),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${ward.winnerName} - turnout ${ward.turnout.toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 11, color: Colors.white54, height: 1.3),
          ),
          Text(
            ward.reason,
            style: const TextStyle(fontSize: 10.5, color: Colors.white38, height: 1.3),
          ),
        ],
      ),
    );
  }
}
