import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import '../people/people_state.dart';
import '../persona/persona_state.dart';
import 'campaign_state.dart';

/// Multi-week campaigns, fought ward by ward.
///
/// A campaign is not one dice roll. It runs for a fixed number of weeks, moves
/// with polling that carries a real margin of error, and can be pushed by
/// ground game, air war, endorsements and negative advertising. Results are
/// decided per ward so the player can read why each area fell.
class CampaignModule extends SimModule {
  @override
  String get id => 'campaign';

  @override
  int get order => 31;

  @override
  Set<String> get interests => {
        EventTypes.campaignStarted,
        EventTypes.campaignEvent,
        EventTypes.personEndorsement,
        EventTypes.scandalExposed,
        EventTypes.byElectionCalled,
        EventTypes.coalitionFormed,
        EventTypes.partyLeaderElected,
        EventTypes.death,
        EventTypes.officeSeek,
        EventTypes.campaignStartRequested,
      };

  @override
  void onTick(SimContext ctx) {
    final campaign = ctx.campaign;
    campaign.setPlayerParty(ctx.parties.playerPartyId);

    if (campaign.wards.isEmpty) campaign.wards.addAll(_defaultWards(ctx));

    // The calendar starts the campaign the player is expected to fight.
    final clock = ctx.state.clock;
    if (!campaign.active) {
      if (clock.isElectionYear && clock.week == 33 && _shouldAutoStart(ctx)) {
        _begin(ctx, _officeForPlayer(ctx));
        ctx.note('The campaign is under way. Six weeks to change the map.',
            cause: 'calendar: campaign season');
      } else if (clock.year % 4 == 2 && clock.week == 20 && _isLocalOffice(ctx.persona)) {
        _begin(ctx, ctx.persona.office == Office.mayor ? 'mayor' : 'councillor');
      }
    }

    if (!campaign.active) return;

    campaign.week += 1;
    campaign.weeksLeft -= 1;
    _poll(ctx);
    _tickEvent(ctx);
    _opponentTurn(ctx);

    if (campaign.weeksLeft <= 0) {
      _resolve(ctx);
      return;
    }

    if (campaign.weeksLeft == 3) {
      _offerFinalStretchCard(ctx);
    }
  }

  bool _isLocalOffice(PersonaState persona) =>
      persona.office == Office.councillor || persona.office == Office.mayor;

  bool _shouldAutoStart(SimContext ctx) {
    final rank = ctx.persona.office.rank;
    return rank >= Office.councillor.rank;
  }

  String _officeForPlayer(SimContext ctx) {
    final office = ctx.persona.office;
    if (office.rank >= Office.president.rank) return 'president';
    if (office.rank >= Office.mp.rank) return 'mp';
    if (office == Office.mayor) return 'mayor';
    return 'councillor';
  }

  void _begin(SimContext ctx, String office) {
    final campaign = ctx.campaign;
    campaign
      ..active = true
      ..office = office
      ..weeksLeft = office == 'president' ? 6 : 5
      ..week = 0
      ..momentum = 0
      ..events = []
      ..lastWards = []
      ..negative = false
      ..endorsements = []
      ..groundSpend = 0
      ..airSpend = 0
      ..hungParliament = false
      ..coalitionFormed = false
      ..coalitionPartnerId = null;
    campaign.polling = _basePoll(ctx, office);
    campaign.marginOfError = 4.0;
    campaign.funds = 0;
    for (final ward in campaign.wards) {
      ward.opponentPressure = 0;
      ward.opponentSpend = 0;
    }
    _setupOpponents(ctx);
    ctx.emit(EventTypes.campaignStarted, data: {'office': office, 'player': true});
    ctx.note('Campaign launched: $office.', cause: 'campaign headquarters');
  }

  double _basePoll(SimContext ctx, String office) {
    final party = ctx.parties.playerParty;
    final national = (party?.support ?? 20).toDouble();
    var poll = national + (ctx.persona.approval - 45) * 0.35 + ctx.persona.fame / 14.0;
    poll += (ctx.parties.standing - 35) / 10.0;
    if (office == 'mayor' || office == 'councillor') poll += 6;
    if (ctx.state.media.scandalPressure > 20) poll -= ctx.state.media.scandalPressure / 10;
    return poll.clamp(5.0, 85.0);
  }

  /// Rival machines start with money and a plan. They are not scenery.
  void _setupOpponents(SimContext ctx) {
    final campaign = ctx.campaign;
    campaign.opponents = [];
    for (final party in ctx.parties.parties) {
      if (party.id == ctx.parties.playerPartyId) continue;
      campaign.opponents.add(OpponentCampaign(
        partyId: party.id,
        name: party.name,
        funds: 6000 + party.support * 900,
        lastMove: 'Booked the town hall and started knocking doors.',
      ));
    }
  }

  /// Each rival spends, targets the player's weakest wards, courts the same
  /// endorsements and answers negative advertising.
  void _opponentTurn(SimContext ctx) {
    final campaign = ctx.campaign;
    if (campaign.opponents.isEmpty) return;
    final wards = campaign.wards;
    if (wards.isEmpty) return;

    for (final rival in campaign.opponents) {
      final budget = 900 + rival.funds ~/ 12;
      final spend = budget.clamp(0, rival.funds);
      rival.funds -= spend;
      rival.spend += spend;

      // Target the two wards where the player looks weakest.
      final ranked = wards.toList()
        ..sort((a, b) => (a.lean + a.incumbency).compareTo(b.lean + b.incumbency));
      final targets = ranked.take(2).toList();
      rival.targetWardIds = targets.map((w) => w.id).toList();
      for (final ward in targets) {
        final push = 2 + spend ~/ 1800;
        ward.opponentPressure = SimContext.clamp(ward.opponentPressure + push, 0, 100);
        ward.opponentSpend += spend ~/ 2;
      }

      // Court a person the player has not locked down.
      final free = ctx.people.living
          .where((p) => !p.retired && p.opinion < 25 && p.power > 30)
          .toList();
      if (free.isNotEmpty && ctx.rng.chance(0.35)) {
        final person = ctx.rng.pick(free);
        rival.endorsements += 1;
        person.opinion = SimContext.clamp(person.opinion - 4, -100, 100);
        person.remember(MemoryEntry(
          year: ctx.year,
          week: ctx.week,
          text: '${rival.name} asked for his endorsement. He listened.',
          delta: -4,
          kind: 'campaign',
        ));
        rival.lastMove = '${person.name} took a call from ${rival.name}.';
        ctx.note('${rival.name} is courting ${person.name}.', cause: 'opposition campaign');
      }

      // Answer a negative ad with one of their own.
      if (campaign.negative && !rival.negative) {
        rival.negative = true;
        campaign.polling = (campaign.polling - 1.8).clamp(3.0, 88.0);
        campaign.events.add(CampaignEvent(
          week: ctx.week,
          year: ctx.year,
          kind: 'counter',
          headline: '${rival.name} answered your negative ad with a harder one.',
          impact: -2,
        ));
        rival.lastMove = 'Bought the same slots you did, with a darker script.';
        ctx.emit(EventTypes.opponentMove, data: {
          'partyId': rival.partyId,
          'kind': 'counter',
        }, because: 'you went negative first');
      } else {
        rival.lastMove = 'Spent \$${spend ~/ 1000}k in ${targets.map((w) => w.name).join(' and ')}.';
      }

      if (rival.spend > 0 && ctx.rng.chance(0.2)) {
        ctx.emit(EventTypes.opponentMove, data: {
          'partyId': rival.partyId,
          'kind': 'ground',
          'wards': rival.targetWardIds,
        });
      }
    }
  }

  void _poll(SimContext ctx) {
    final campaign = ctx.campaign;
    final drift = ctx.rng.gaussian(0, 1.5);
    final momentumEffect = campaign.momentum * 0.12;
    final negativity = campaign.negative ? 1.2 : 0;
    campaign.polling = (campaign.polling + momentumEffect + negativity + drift).clamp(3.0, 88.0);
    campaign.marginOfError = (4.6 - campaign.groundSpend / 2500.0 - campaign.endorsements.length * 0.25)
        .clamp(1.6, 5.5);
    campaign.momentum = SimContext.clamp(campaign.momentum - 2, 0, 100);
  }

  void _tickEvent(SimContext ctx) {
    final campaign = ctx.campaign;
    final roll = ctx.rng.nextDouble();
    final officeWord = campaign.office == 'president' ? 'country' : 'seat';
    late CampaignEvent event;
    if (roll < 0.18) {
      event = CampaignEvent(
        week: ctx.week,
        year: ctx.year,
        kind: 'debate',
        headline: 'A televised debate: you held the room, and the $officeWord noticed.',
        impact: ctx.rng.range(3, 7),
      );
    } else if (roll < 0.34) {
      event = CampaignEvent(
        week: ctx.week,
        year: ctx.year,
        kind: 'weather',
        headline: ctx.rng.chance(0.5)
            ? 'Storms flooded the low wards. Turnout will suffer.'
            : 'A warm dry week. People stood outside and listened.',
        impact: ctx.rng.chance(0.5) ? -4 : 3,
      );
    } else if (roll < 0.5) {
      event = CampaignEvent(
        week: ctx.week,
        year: ctx.year,
        kind: 'gaffe',
        headline: ctx.rng.pick(const [
          'You called a voter by the wrong name on camera.',
          'A hot mic caught your view of the party leader.',
          'Your leaflet had the wrong date on it. Twice.',
          'You were photographed asleep at a factory visit.',
        ]),
        impact: -ctx.rng.range(2, 6),
      );
    } else if (roll < 0.68) {
      event = CampaignEvent(
        week: ctx.week,
        year: ctx.year,
        kind: 'attack',
        headline: 'The opposition bought the billboards on your route home.',
        impact: -ctx.rng.range(1, 4),
      );
    } else if (roll < 0.85) {
      final ally = ctx.people.closestAlly;
      event = CampaignEvent(
        week: ctx.week,
        year: ctx.year,
        kind: 'endorsement',
        headline: ally == null
            ? 'A retired minister endorsed you without being asked.'
            : '${ally.name} stood next to you at a rally and meant it.',
        impact: ctx.rng.range(2, 5),
      );
      if (ally != null) campaign.endorsements.add(ally.id);
    } else {
      event = CampaignEvent(
        week: ctx.week,
        year: ctx.year,
        kind: 'press',
        headline: 'A profile piece: "the most interesting candidate in the race".',
        impact: ctx.rng.range(1, 4),
      );
    }
    campaign.events.add(event);
    if (campaign.events.length > 24) campaign.events.removeAt(0);
    campaign.polling = (campaign.polling + event.impact).clamp(3.0, 88.0);
    ctx.emit(EventTypes.campaignEvent, data: {
      'kind': event.kind,
      'headline': event.headline,
      'impact': event.impact,
    });
    ctx.emit(EventTypes.campaignPoll, data: {
      'polling': double.parse(campaign.polling.toStringAsFixed(1)),
      'moe': double.parse(campaign.marginOfError.toStringAsFixed(1)),
    });
    ctx.note(event.headline, cause: 'campaign week ${campaign.week}');
  }

  void _offerFinalStretchCard(SimContext ctx) {
    if (ctx.state.pendingCards.length >= 4) return;
    final campaign = ctx.campaign;
    ctx.offerCard(DecisionCard(
      id: 'camp_final_${ctx.tick}',
      module: id,
      category: 'politics',
      title: 'Three weeks left: how do you close?',
      body: 'The poll has you at ${campaign.polling.toStringAsFixed(1)} percent, plus or minus '
          '${campaign.marginOfError.toStringAsFixed(1)}. The map is in front of you. So is your bank balance.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'ground',
          label: 'All-in on the ground game',
          hint: 'Three thousand. The margin of error shrinks.',
          outcome: 'Every doorstep in the target wards was knocked twice.',
          deltas: {'p.cash': -3000, 'p.health': -3},
          emits: [
            {'type': EventTypes.campaignSpend, 'kind': 'ground', 'amount': 3000},
          ],
          requires: const {'cash': 3000},
        ),
        CardOption(
          id: 'negative',
          label: 'Go negative in the last week',
          hint: 'Big swing now. It will be remembered.',
          outcome: 'The ad ran. It worked. Nobody shook your hand at the count.',
          deltas: {'p.notoriety': 4, 'media.heat': 6, 'p.integrity': -3},
          emits: [
            {'type': EventTypes.campaignSpend, 'kind': 'negative', 'amount': 0},
          ],
        ),
        CardOption(
          id: 'coalition',
          label: 'Publicly offer a coalition deal',
          hint: 'Wider appeal, angry base.',
          outcome: 'You offered the smaller party two ministries. Your own activists went quiet.',
          deltas: {'party.standing': -4, 'p.influence': -1},
          emits: [
            {'type': EventTypes.campaignSpend, 'kind': 'coalition', 'amount': 0},
          ],
        ),
      ],
    ));
  }

  /// Resolves the campaign ward by ward and writes the readable breakdown.
  void _resolve(SimContext ctx) {
    final campaign = ctx.campaign;
    final playerPartyId = ctx.parties.playerPartyId;
    final endorsements = campaign.endorsements.length;
    final weather = ctx.rng.range(-2, 2);
    final results = <WardResult>[];
    final partyNames = <String, String>{
      for (final p in ctx.parties.parties) p.id: p.name,
    };

    for (final ward in campaign.wards) {
      final samePartyIncumbent = ward.incumbentPartyId == playerPartyId;
      final seatEffect = samePartyIncumbent ? ward.incumbency.toDouble() : 0.0;
      final leanSwing = (ward.lean - 40) * 0.35;
      final nationalSwing = (campaign.polling - 35) * 0.55;
      final ground = campaign.groundSpend / 1200.0;
      final endors = endorsements * 0.8;
      final negative = campaign.negative ? 1.5 : 0.0;
      final noise = ctx.rng.gaussian(0, 2.2);
      final rivalPressure = ward.opponentPressure * 0.35;
      final share = (ward.lean + leanSwing + nationalSwing + ground + endors + negative +
              seatEffect + weather + noise + 6 - rivalPressure)
          .clamp(2.0, 92.0);

      // Rival shares: use party support with a ward level wobble.
      String winnerId = playerPartyId;
      var winnerShare = share;
      for (final party in ctx.parties.parties) {
        if (party.id == playerPartyId) continue;
        final pressure = campaign.opponents
            .where((o) => o.partyId == party.id)
            .fold<double>(0, (sum, o) => sum + (o.targetWardIds.contains(ward.id) ? 3.0 : 0));
        final rival = (party.support * (0.68 + ctx.rng.nextDouble() * 0.4) +
                (ward.incumbentPartyId == party.id ? ward.incumbency.toDouble() : 0) +
                pressure +
                ctx.rng.gaussian(0, 2.0))
            .clamp(1.0, 80.0);
        if (rival > winnerShare) {
          winnerShare = rival;
          winnerId = party.id;
        }
      }

      final turnout = (ward.turnout +
              (campaign.groundSpend > 2000 ? 2 : -1) +
              (campaign.negative ? -2 : 1) +
              ctx.rng.range(-4, 4))
          .clamp(28, 86);

      final reasons = <String>[];
      if (samePartyIncumbent) reasons.add('your incumbency held ${ward.incumbency} points');
      if (campaign.groundSpend > 0) reasons.add('the ground game added ${ground.toStringAsFixed(1)}');
      if (endorsements > 0) reasons.add('$endorsements endorsements moved the ward');
      if (campaign.negative) reasons.add('the negative ad bought a point');
      if (ward.opponentPressure > 0) {
        reasons.add('rivals spent \$${ward.opponentSpend} here and cut your share');
      }
      if (weather < 0) reasons.add('bad weather cut turnout');
      if (reasons.isEmpty) reasons.add('no campaign effort reached this ward');

      results.add(WardResult(
        wardId: ward.id,
        name: ward.name,
        share: double.parse(share.toStringAsFixed(1)),
        turnout: turnout.toDouble(),
        winnerPartyId: winnerId,
        winnerName: partyNames[winnerId] ?? 'Independent',
        reason: reasons.join('; '),
      ));
      ward
        ..lastShare = double.parse(share.toStringAsFixed(1))
        ..lastWinner = winnerId;
    }

    final seats = <String, int>{};
    for (final result in results) {
      seats[result.winnerPartyId] = (seats[result.winnerPartyId] ?? 0) + 1;
    }
    final myWards = results.where((r) => r.winnerPartyId == playerPartyId).length;
    final ownWard = _ownWard(ctx);

    campaign
      ..active = false
      ..weeksLeft = 0
      ..lastWards = results
      ..lastSeatsByParty = seats
      ..lastWon = myWards > (results.length / 2).floor()
      ..lastShare = ownWard?.lastShare ?? 0
      ..lastOffice = campaign.office
      ..lastResolvedTick = ctx.tick
      ..campaignsFought += 1;
    if (campaign.lastWon) campaign.campaignsWon += 1;

    ctx.legacy.electionsFought += 1;
    ctx.emit(EventTypes.campaignFinished, data: {
      'office': campaign.office,
      'won': campaign.lastWon,
      'wardsWon': myWards,
      'wards': results.length,
      'share': campaign.lastShare,
    }, because: 'ward by ward count');
    ctx.note(
      'Count complete: $myWards of ${results.length} wards. '
      '${campaign.lastWon ? "You won." : "You lost."}',
      cause: 'ward level results',
    );

    _applyOutcome(ctx, campaign.office, campaign.lastWon, myWards, results.length);
  }

  Ward? _ownWard(SimContext ctx) {
    final id = ctx.elections.playerConstituencyId;
    for (final ward in ctx.campaign.wards) {
      if (ward.id == id || ward.region == ctx.persona.region) return ward;
    }
    return ctx.campaign.wards.isEmpty ? null : ctx.campaign.wards.first;
  }

  void _applyOutcome(SimContext ctx, String office, bool won, int wardsWon, int totalWards) {
    final persona = ctx.persona;
    final campaign = ctx.campaign;
    final majority = wardsWon > totalWards ~/ 2;

    if (!won) {
      ctx.emit(EventTypes.electionLost, data: {'office': office, 'share': campaign.lastShare});
      if (office == 'councillor' && persona.office == Office.councillor) {
        ctx.emit(EventTypes.fired, data: {'reason': 'lost the council seat'});
        persona.office = Office.partyWorker;
        persona.officeSinceYear = ctx.year;
      } else if (office == 'mayor' && persona.office == Office.mayor) {
        ctx.emit(EventTypes.fired, data: {'reason': 'lost the mayoralty'});
        persona.office = Office.councillor;
        persona.officeSinceYear = ctx.year;
      } else if (office == 'president' && persona.office == Office.president) {
        ctx.emit(EventTypes.fired, data: {'reason': 'lost the general election'});
        persona.office = Office.mp;
        persona.officeSinceYear = ctx.year;
        ctx.parties.isLeader = false;
      } else if (office == 'mp' && persona.office == Office.mp) {
        ctx.emit(EventTypes.fired, data: {'reason': 'lost the seat'});
        persona.office = Office.partyWorker;
      }
      ctx.legacy.score -= 2;
      return;
    }

    ctx.legacy.electionsWon += 1;
    ctx.unlock('campaigner', 'Won a campaign ward by ward');
    ctx.emit(EventTypes.electionWon, data: {
      'office': office,
      'share': campaign.lastShare,
      'wards': wardsWon,
    });
    switch (office) {
      case 'councillor':
        if (persona.office.rank < Office.councillor.rank) {
          ctx.emit(EventTypes.promotionGained, data: {'to': 'councillor'});
        }
      case 'mayor':
        if (persona.office.rank < Office.mayor.rank) {
          ctx.emit(EventTypes.promotionGained, data: {'to': 'mayor'});
        }
      case 'mp':
        if (persona.office.rank < Office.mp.rank) {
          ctx.emit(EventTypes.promotionGained, data: {'to': 'mp'});
        }
      case 'president':
        if (!majority) {
          campaign
            ..hungParliament = true
            ..coalitionFormed = false;
          ctx.emit(EventTypes.hungParliament, data: {'wardsWon': wardsWon, 'total': totalWards});
          ctx.note('No majority. You have to negotiate to govern.', cause: 'hung parliament');
        } else {
          campaign
            ..hungParliament = false
            ..coalitionFormed = true;
          if (persona.office.rank < Office.president.rank && ctx.parties.isLeader) {
            ctx.emit(EventTypes.promotionGained, data: {'to': 'president'});
          }
          ctx.emit(EventTypes.coalitionFormed, data: {'partyId': ctx.parties.playerPartyId});
        }
      default:
        break;
    }
    persona.termEndsYear = ctx.year + 4;
    ctx.legacy.score += office == 'president' ? 6 : 3;
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final campaign = ctx.campaign;
    switch (event.type) {
      case EventTypes.campaignStarted:
        if (event.flag('player') || campaign.active) break;
        if (!campaign.active && campaign.lastOffice != null) {
          ctx.note('The party has started its campaign without you.');
        }
      case EventTypes.campaignEvent:
        break;
      case EventTypes.campaignSpend:
        if (!campaign.active) break;
        final kind = event.str('kind');
        if (kind == 'negative') {
          campaign.negative = true;
          campaign.polling = (campaign.polling + 2).clamp(3.0, 88.0);
        } else if (kind == 'ground') {
          campaign.groundSpend += event.n('amount').toInt();
          campaign.polling = (campaign.polling + 1).clamp(3.0, 88.0);
        } else if (kind == 'coalition') {
          campaign.coalitionTalks += 1;
        }
      case EventTypes.personEndorsement:
        if (!campaign.active) break;
        final id = event.str('personId');
        if (id.isNotEmpty && !campaign.endorsements.contains(id)) {
          campaign.endorsements.add(id);
          campaign.polling = (campaign.polling + 1.5).clamp(3.0, 88.0);
          ctx.note('${event.str('name')} endorsed you. The ward teams noticed.',
              cause: 'endorsement');
        }
      case EventTypes.scandalExposed:
        if (!campaign.active) break;
        campaign.polling =
            (campaign.polling - event.n('severity') / 6).clamp(3.0, 88.0);
        campaign.events.add(CampaignEvent(
          week: ctx.week,
          year: ctx.year,
          kind: 'scandal',
          headline: 'The scandal hit mid-campaign: ${event.str('title')}.',
          impact: -(event.n('severity') ~/ 6),
        ));
      case EventTypes.byElectionCalled:
        if (campaign.active) break;
        ctx.note('A by-election has been called. A seat is open in the city.',
            cause: event.str('reason'));
        _offerByElectionCard(ctx);
      case EventTypes.partyLeaderElected:
        campaign.leadershipChallenge = false;
      case EventTypes.officeSeek:
        if (campaign.active) break;
        final office = event.str('office');
        if (office.isEmpty) break;
        _begin(ctx, office);
        ctx.note('You entered the race for $office.', cause: 'you filed the papers');
      case EventTypes.campaignStartRequested:
        if (campaign.active) break;
        _begin(ctx, event.str('office').isEmpty ? 'councillor' : event.str('office'));
      default:
        break;
    }
  }

  void _offerByElectionCard(SimContext ctx) {
    if (ctx.state.pendingCards.length >= 4) return;
    final ward = ctx.rng.pickOrNull(ctx.campaign.wards);
    if (ward == null) return;
    ctx.offerCard(DecisionCard(
      id: 'bye_${ctx.tick}',
      module: id,
      category: 'politics',
      title: 'By-election in ${ward.name}',
      body: 'A seat fell open. The party needs a name on the ballot in eleven days and the '
          'local association is already arguing.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'stand',
          label: 'Put yourself forward',
          hint: 'Starts a short campaign. Costs your time.',
          outcome: 'You put your name in. The association stopped arguing for a day.',
          deltas: {'p.stress': 6},
          emits: [
            {'type': EventTypes.campaignStartRequested, 'office': 'councillor', 'weeks': 2},
          ],
        ),
        const CardOption(
          id: 'ally',
          label: 'Back a local ally',
          hint: 'Builds a friendship, no glory.',
          outcome: 'Your ally took the nomination. They will remember the call.',
          deltas: {'party.standing': 1},
        ),
        const CardOption(
          id: 'skip',
          label: 'Stay out of it',
          hint: 'No cost, no gain.',
          outcome: 'The seat went to someone else. Life went on.',
        ),
      ],
    ));
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    final campaign = ctx.campaign;
    switch (action) {
      case 'startCampaign':
        final office = args['office'] as String? ?? 'councillor';
        if (campaign.active) return true;
        final reason = _requirementFailure(ctx, office);
        if (reason != null) {
          ctx.note('You cannot enter that race yet: $reason', cause: 'office requirements');
          return true;
        }
        final weeks = (args['weeks'] as num?)?.toInt();
        _begin(ctx, office);
        if (weeks != null) campaign.weeksLeft = weeks;
        return true;
      case 'campaignSpend':
        final kind = args['kind'] as String? ?? 'ground';
        final amounts = {'ground': 3000, 'air': 6000, 'negative': 2500, 'coalition': 0};
        final cost = amounts[kind] ?? 0;
        if (cost > 0 && ctx.persona.cash < cost) {
          ctx.note('Not enough cash for that.');
          return true;
        }
        ctx.persona.cash -= cost;
        if (!campaign.active) {
          if (campaign.lastWards.isNotEmpty) ctx.note('The campaign is over.');
          return true;
        }
        switch (kind) {
          case 'ground':
            campaign.groundSpend += cost;
            campaign.momentum = SimContext.clamp(campaign.momentum + 8, 0, 100);
            campaign.polling = (campaign.polling + 1.5).clamp(3.0, 88.0);
            ctx.note('You put money into the ground game.', cause: 'campaign spend');
          case 'air':
            campaign.airSpend += cost;
            campaign.momentum = SimContext.clamp(campaign.momentum + 12, 0, 100);
            campaign.polling = (campaign.polling + 2.5).clamp(3.0, 88.0);
            ctx.media.pressRelations = SimContext.clamp(ctx.media.pressRelations - 1, 0, 100);
            ctx.note('You bought airtime.', cause: 'campaign spend');
          case 'negative':
            campaign.negative = true;
            campaign.polling = (campaign.polling + 3).clamp(3.0, 88.0);
            campaign.momentum = SimContext.clamp(campaign.momentum + 5, 0, 100);
            ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 3, 0, 100);
            ctx.note('The negative ad is on air.', cause: 'you approved it');
          case 'coalition':
            campaign.coalitionTalks += 1;
            campaign.polling = (campaign.polling + 1).clamp(3.0, 88.0);
            ctx.parties.standing = SimContext.clamp(ctx.parties.standing - 2, 0, 100);
            ctx.note('You floated a coalition in public.', cause: 'coalition politics');
        }
        return true;
      case 'formCoalition':
        if (!campaign.hungParliament) {
          ctx.note('There is no hung parliament to negotiate.');
          return true;
        }
        final partnerId = args['partyId'] as String?;
        final partner = ctx.parties.byId(partnerId ?? '');
        if (partner == null) return true;
        final distance = ctx.parties.playerParty?.ideology.distanceTo(partner.ideology) ?? 50;
        final chance = (0.75 -
                distance / 120 +
                ctx.persona.skill('dealMaking') / 220 +
                ctx.persona.charisma / 400 -
                ctx.patronage.cronyism / 300)
            .clamp(0.05, 0.95);
        if (ctx.rng.chance(chance)) {
          campaign
            ..coalitionFormed = true
            ..hungParliament = false
            ..coalitionPartnerId = partner.id;
          ctx.emit(EventTypes.coalitionFormed, data: {'partyId': partner.id});
          ctx.unlock('coalition', 'Formed a coalition');
          ctx.note('${partner.name} signed. You can govern.', cause: 'coalition agreement');
          if (ctx.persona.office.rank < Office.president.rank) {
            ctx.emit(EventTypes.promotionGained, data: {'to': 'president'});
          }
        } else {
          campaign.hungParliament = false;
          ctx.emit(EventTypes.coalitionFailed, data: {'partyId': partner.id});
          ctx.note('${partner.name} walked away from the table. The opposition gets the first try.',
              cause: 'coalition talks failed');
          if (ctx.persona.office == Office.president) {
            ctx.persona.office = Office.mp;
            ctx.parties.isLeader = false;
          }
        }
        return true;
      case 'leadershipChallenge':
        if (ctx.parties.isLeader) {
          ctx.note('You already lead the party.');
          return true;
        }
        if (ctx.persona.office.rank < Office.mp.rank) {
          ctx.note('Backbenchers only. You need a seat first.');
          return true;
        }
        _leadershipBallot(ctx);
        return true;
      case 'callSpill':
        if (!ctx.parties.isLeader) return true;
        final risk = 0.35 +
            (50 - ctx.parties.standing) / 120 +
            (50 - ctx.parties.discipline) / 160;
        if (risk > 0.62) {
          ctx.parties.isLeader = false;
          ctx.emit(EventTypes.leadershipSpill, data: {'won': false});
          ctx.note('You called a spill and lost it. The party has a new leader.',
              cause: 'your own backbenchers');
          if (ctx.persona.office == Office.president) {
            ctx.persona.office = Office.mp;
          }
        } else {
          ctx.parties.primarySupport = SimContext.clamp(ctx.parties.primarySupport + 15, 0, 100);
          ctx.emit(EventTypes.leadershipSpill, data: {'won': true});
          ctx.note('You called a spill and won it. The party is quieter now.',
              cause: 'you called their bluff');
        }
        return true;
      default:
        return false;
    }
  }

  String? _requirementFailure(SimContext ctx, String office) {
    final persona = ctx.persona;
    switch (office) {
      case 'councillor':
        if (ctx.parties.standing < 15) return 'party standing 15';
        return null;
      case 'mayor':
        if (persona.office.rank < Office.councillor.rank) return 'a council seat first';
        if (ctx.parties.standing < 30) return 'party standing 30';
        return null;
      case 'mp':
        if (ctx.parties.standing < 25) return 'party standing 25';
        if (persona.fame < 8) return 'fame 8';
        return null;
      case 'minister':
        if (persona.office.rank < Office.mp.rank) return 'a seat in the house';
        if (ctx.parties.standing < 45) return 'party standing 45';
        return null;
      case 'president':
        if (!ctx.parties.isLeader) return 'the party leadership';
        if (persona.office.rank < Office.mp.rank) return 'a seat in the house';
        return null;
      default:
        return null;
    }
  }

  void _leadershipBallot(SimContext ctx) {
    final score = ctx.parties.primarySupport +
        ctx.parties.standing ~/ 2 +
        ctx.persona.charisma ~/ 3 +
        ctx.persona.skill('oratory') ~/ 2 +
        (ctx.persona.fame ~/ 3) -
        ctx.persona.notoriety ~/ 3;
    final threshold = 55 + ctx.rng.range(-8, 8);
    ctx.legacy.electionsFought += 1;
    if (score >= threshold) {
      ctx.parties.isLeader = true;
      ctx.campaign.primariesWon += 1;
      ctx.emit(EventTypes.partyLeaderElected, data: {'name': ctx.persona.name});
      ctx.emit(EventTypes.promotionGained, data: {'to': 'partyLeader'});
      ctx.note('You won the leadership ballot with $score votes to spare.',
          cause: 'primary challenge');
    } else {
      ctx.parties.primarySupport = SimContext.clamp(ctx.parties.primarySupport - 12, 0, 100);
      ctx.parties.standing = SimContext.clamp(ctx.parties.standing - 8, 0, 100);
      ctx.emit(EventTypes.primaryHeld, data: {'won': false});
      ctx.note('You lost the leadership ballot. The winner thanked you for standing.',
          cause: 'primary challenge');
    }
  }

  List<Ward> _defaultWards(SimContext ctx) {
    const names = [
      'Harbour', 'Northgate', 'Mill Row', 'Cathedral', 'Eastfield', 'Riverside',
      'Foundry', 'University', 'Greenway', 'Old Town', 'Airport', 'Southmoor',
    ];
    const regions = [
      'Capital District', 'Northern Coast', 'Industrial Belt', 'Southern Hills',
    ];
    final out = <Ward>[];
    for (var i = 0; i < names.length; i++) {
      final party = ctx.parties.parties.isEmpty
          ? 'unity'
          : ctx.parties.parties[i % ctx.parties.parties.length].id;
      out.add(Ward(
        id: 'ward_${i + 1}',
        name: names[i],
        region: regions[i % regions.length],
        lean: ctx.rng.range(30, 55),
        turnout: ctx.rng.range(45, 68),
        incumbency: ctx.rng.range(2, 8),
        incumbentPartyId: party,
      ));
    }
    return out;
  }
}
