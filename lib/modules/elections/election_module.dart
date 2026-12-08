import '../../core/bus/sim_event.dart';
import '../../core/clock/game_clock.dart';
import '../../core/decision_card.dart';
import '../../core/difficulty.dart';
import '../../core/module.dart';
import '../parties/party_state.dart';
import '../persona/persona_state.dart';
import 'election_state.dart';

/// Constituency and national elections.
///
/// The result is a function of things the player has been doing in other
/// modules: approval from media, growth from the economy, standing in the
/// party, cash spent on the ground, weather on the day, and incumbency.
class ElectionsModule extends SimModule {
  @override
  String get id => 'elections';

  @override
  int get order => 30;

  @override
  Set<String> get interests => {
        EventTypes.campaignStarted,
        EventTypes.billPassed,
        EventTypes.recessionStarted,
        EventTypes.scandalExposed,
        EventTypes.factionSplit,
        EventTypes.electionWon,
        EventTypes.electionLost,
        EventTypes.partyLeaderElected,
      };

  @override
  void onTick(SimContext ctx) {
    final clock = ctx.state.clock;
    if (clock.isElectionYear && clock.week == CalendarPhasesElection.generalWeek) {
      runGeneralElection(ctx, local: false);
    } else if (clock.year % 4 == 2 && clock.week == CalendarPhasesElection.localWeek) {
      runGeneralElection(ctx, local: true);
    }

    if (clock.isCampaignSeason) {
      ctx.elections.campaignMomentum =
          SimContext.clamp(ctx.elections.campaignMomentum - 1, 0, 100);
      if (clock.week % 2 == 0) _campaignCard(ctx);
    }
    if (ctx.persona.office == Office.mp && ctx.year >= ctx.persona.termEndsYear) {
      ctx.note('Your term is up. Everything rests on the coming election.');
    }
  }

  /// Runs a full national election. Public so tests can call it directly.
  void runGeneralElection(SimContext ctx, {required bool local}) {
    final parties = ctx.parties;
    final elections = ctx.elections;
    final totalSeats = local ? elections.constituencies.length * 2 : 300;
    final incumbentPartyId = _incumbentPartyId(ctx);

    final shares = <String, double>{};
    for (final party in parties.parties) {
      var share = party.support.toDouble();
      share += _nationalEffects(ctx, party.id, incumbentPartyId, local: local);
      share += ctx.rng.gaussian(0, 1.1);
      shares[party.id] = share < 1 ? 1 : share;
    }
    _normalise(shares);

    final seats = _allocateSeats(ctx, shares, totalSeats);
    final results = <String, int>{};
    for (final party in parties.parties) {
      results[party.id] = seats[party.id] ?? 0;
    }

    final playerPartyId = parties.playerPartyId;
    final playerSeat = elections.playerSeat ?? elections.byId(elections.playerConstituencyId);
    double playerShare = 0;
    var playerWin = false;
    String? playerRival;

    if (playerSeat != null) {
      final seatIndex = elections.constituencies.indexOf(playerSeat);
      final outcome = _constituencyResult(ctx, playerSeat, shares, seatIndex);
      playerShare = outcome.playerShare;
      playerWin = outcome.win;
      playerRival = outcome.rivalName;
      elections.lastVoteShare = playerShare;
      elections.lastTurnout = outcome.turnout;
    }

    final mySeats = results[playerPartyId] ?? 0;
    final bestSeats = results.values.reduce((a, b) => a > b ? a : b);
    final leader = parties.parties.firstWhere(
      (p) => (results[p.id] ?? 0) == bestSeats,
      orElse: () => parties.parties.first,
    );

    elections.history.add(ElectionOutcome(
      year: ctx.year,
      partyId: playerPartyId,
      partyName: parties.playerParty?.name ?? 'Independent',
      seatsWon: mySeats,
      voteShare: double.parse(shares[playerPartyId]!.toStringAsFixed(1)),
    ));
    elections.lastElectionYear = ctx.year;
    elections.lastWon = playerWin;
    elections.lastSeatsWon = mySeats;
    elections.lastLeadingPartyName = leader.name;
    elections.running = false;
    elections.campaignMomentum = 0;

    ctx.legacy.electionsFought++;
    ctx.emit(EventTypes.electionHeld, data: {
      'year': ctx.year,
      'local': local,
      'seatsByParty': results,
      'leadingPartyId': leader.id,
      'leadingPartyName': leader.name,
      'playerShare': playerShare,
      'playerWin': playerWin,
      'totalSeats': totalSeats,
    }, because: local ? 'local elections' : 'general election');

    ctx.note('${leader.name} leads with $bestSeats of $totalSeats seats.', cause: 'election result');

    if (local) {
      _resolveLocal(ctx, playerWin, playerShare);
    } else {
      _resolveGeneral(ctx, playerWin, playerShare, mySeats, bestSeats, leader, playerRival);
    }

    if (ctx.economy.inRecession) {
      ctx.note('The recession did the talking. Incumbents paid for it.', cause: 'economy');
    }
  }

  String _incumbentPartyId(SimContext ctx) {
    Party? biggest;
    for (final p in ctx.parties.parties) {
      if (biggest == null || p.seats > biggest.seats) biggest = p;
    }
    return biggest?.id ?? ctx.parties.playerPartyId;
  }

  double _nationalEffects(SimContext ctx, String partyId, String incumbentId, {required bool local}) {
    final isIncumbent = partyId == incumbentId;
    final isPlayer = partyId == ctx.parties.playerPartyId;
    final economyMood = ctx.economy.publicMood; // -1..1
    var effect = economyMood * (isIncumbent ? 7.5 : -2.0);
    effect -= (ctx.media.scandalPressure / 8) * (isIncumbent ? 1.2 : 0.4);
    effect += (ctx.media.pressRelations - 45) / 18.0;

    if (isPlayer) {
      effect += (ctx.persona.approval - 45) * 0.28;
      effect += ctx.persona.fame / 20.0;
      effect += (ctx.parties.standing - 35) / 12.0;
      effect += ctx.elections.campaignMomentum / 8.0;
      effect -= ctx.persona.criminalRecord / 14.0;
      effect += ctx.state.difficulty.electionBonus * (local ? 0.6 : 1.0);
    }
    if (local) effect *= 0.55;
    return effect;
  }

  void _normalise(Map<String, double> shares) {
    final total = shares.values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;
    shares.updateAll((_, v) => v / total * 100);
  }

  Map<String, int> _allocateSeats(SimContext ctx, Map<String, double> shares, int totalSeats) {
    final ids = shares.keys.toList();
    final weights = ids.map((id) => shares[id]!).toList();
    final seats = <String, int>{ for (final id in ids) id: 0 };
    for (var i = 0; i < totalSeats; i++) {
      final jittered = <double>[];
      for (final w in weights) {
        jittered.add(w * (0.65 + ctx.rng.nextDouble() * 0.7));
      }
      final winner = ctx.rng.weighted(ids, jittered);
      seats[winner] = (seats[winner] ?? 0) + 1;
    }
    return seats;
  }

  _ConstituencyOutcome _constituencyResult(
    SimContext ctx,
    Constituency seat,
    Map<String, double> shares,
    int index,
  ) {
    final turnout = (seat.turnout +
            ctx.rng.range(-6, 6) +
            (ctx.economy.inRecession ? 4 : 0) -
            (ctx.persona.fame > 60 ? -2 : 0))
        .clamp(35, 88);
    final weather = ctx.rng.nextDouble();

    final playerParty = ctx.parties.playerPartyId;
    var playerShare = (shares[playerParty] ?? 10) +
        (ctx.persona.approval - 45) * 0.22 +
        ctx.elections.campaignMomentum * 0.25 +
        (ctx.persona.charisma - 45) * 0.12 +
        ctx.persona.skill('oratory') * 0.08 +
        (seat.hasPlayerSeat ? 4.5 : (seat.incumbentPartyId == playerParty ? 2.5 : -1.5)) -
        seat.gerrymander * 0.9 +
        (weather < 0.3 ? -1.5 : 0.6);
    playerShare += ctx.rng.gaussian(0, 1.4);
    if (playerShare < 1) playerShare = 1;

    var bestRival = 0.0;
    String? rivalName;
    for (final party in ctx.parties.parties) {
      if (party.id == playerParty) continue;
      final rivalShare = (shares[party.id] ?? 8) +
          (seat.incumbentPartyId == party.id ? 3.2 : 0) +
          ctx.rng.gaussian(0, 1.0);
      if (rivalShare > bestRival) {
        bestRival = rivalShare;
        rivalName = party.name;
      }
    }
    return _ConstituencyOutcome(
      playerShare: double.parse(playerShare.toStringAsFixed(1)),
      win: playerShare > bestRival,
      rivalName: rivalName,
      turnout: turnout.toDouble(),
    );
  }

  void _resolveLocal(SimContext ctx, bool win, double share) {
    if (ctx.tick - ctx.campaign.lastResolvedTick < 10) return;
    final office = ctx.persona.office;
    if (win && office.rank < Office.councillor.rank) {
      ctx.emit(EventTypes.promotionGained, data: {'to': 'councillor'});
      ctx.legacy.score += 3;
    } else if (win && office == Office.councillor) {
      ctx.persona.termEndsYear = ctx.year + 4;
      ctx.emit(EventTypes.electionWon, data: {'office': 'councillor', 'share': share});
      ctx.legacy.electionsWon++;
    } else if (!win && office == Office.councillor) {
      ctx.emit(EventTypes.fired, data: {'reason': 'lost council seat'});
      ctx.emit(EventTypes.electionLost, data: {'office': 'councillor', 'share': share});
    }
  }

  void _resolveGeneral(
    SimContext ctx,
    bool win,
    double share,
    int mySeats,
    int bestSeats,
    Party leader,
    String? rivalName,
  ) {
    if (ctx.tick - ctx.campaign.lastResolvedTick < 10) return;
    final p = ctx.persona;
    final majority = mySeats > ctx.legislature.totalSeats ~/ 2;
    final isPlayerPartyLeading = leader.id == ctx.parties.playerPartyId;

    if (win) {
      ctx.legacy.electionsWon++;
      ctx.emit(EventTypes.electionWon, data: {'share': share, 'seats': mySeats});
      if (p.office.rank < Office.mp.rank) {
        ctx.emit(EventTypes.promotionGained, data: {'to': 'mp'});
        p.termEndsYear = ctx.year + 4;
        ctx.note('You are the member of parliament for your seat.', cause: 'won the seat');
      } else {
        p.termEndsYear = ctx.year + 4;
        ctx.note('You held your seat with $share percent.', cause: 'won the seat');
      }
      if (isPlayerPartyLeading && majority && ctx.parties.isLeader) {
        ctx.emit(EventTypes.promotionGained, data: {'to': 'president'});
        ctx.emit(EventTypes.coalitionFormed, data: {'partyId': leader.id});
        ctx.note('Your party has a majority. You are forming a government.',
            cause: 'majority in the house');
      } else if (isPlayerPartyLeading && !majority) {
        ctx.emit(EventTypes.coalitionFormed, data: {'partyId': leader.id, 'minority': true});
      }
    } else {
      ctx.emit(EventTypes.electionLost, data: {
        'share': share,
        'rival': rivalName ?? 'the other candidate',
      });
      ctx.note('You lost the seat to ${rivalName ?? 'a rival'} with $share percent.',
          cause: 'constituency result');
      if (p.office.rank >= Office.mp.rank) {
        ctx.emit(EventTypes.fired, data: {'reason': 'lost seat'});
      }
    }

    if (ctx.parties.isLeader && !isPlayerPartyLeading) {
      ctx.emit(EventTypes.resigned, data: {'reason': 'lost the general election'});
      ctx.parties.isLeader = false;
    }
  }

  void _campaignCard(SimContext ctx) {
    final id = 'camp_${ctx.tick}';
    final seat = ctx.elections.playerSeat;
    ctx.elections.running = true;
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: 'Campaign headquarters, ${ctx.state.clock.year}',
      body: 'Your agent has the map on the wall and three ways to spend the last weeks. '
          '${seat?.name ?? 'Your seat'} is ${seat?.margin.toStringAsFixed(1) ?? "6.0"} points '
          'on paper. Paper is not a ballot.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'ground',
          label: 'Ground game: knock on every door',
          hint: '\$2,500. Momentum up, health down.',
          outcome: 'Volunteers flooded the estates. Your knees filed a complaint.',
          deltas: {'p.cash': -2500, 'p.health': -3, 'p.stress': 5},
          emits: [
            {'type': EventTypes.campaignStarted, 'investment': 14},
          ],
          requires: const {'cash': 2500},
        ),
        CardOption(
          id: 'air',
          label: 'Air war: buy the billboards',
          hint: '\$5,000. Big momentum, press may sneer.',
          outcome: 'Your face was on every bus in the city. So was the opposition\'s reply ad.',
          deltas: {'p.cash': -5000, 'media.press': -2},
          emits: [
            {'type': EventTypes.campaignStarted, 'investment': 22},
          ],
          requires: const {'cash': 5000},
        ),
        const CardOption(
          id: 'free',
          label: 'Do the free stuff: hustings and radio',
          hint: 'No cash. Modest momentum, some stress.',
          outcome: 'You answered the same question nine times and won the last one.',
          deltas: {'p.stress': 6, 'p.fame': 1},
          emits: [
            {'type': EventTypes.campaignStarted, 'investment': 7},
          ],
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    switch (event.type) {
      case EventTypes.campaignStarted:
        final investment = event.n('investment');
        ctx.elections.campaignMomentum = SimContext.clamp(
          ctx.elections.campaignMomentum + (investment > 0 ? investment.toInt() : 2),
          0,
          100,
        );
      case EventTypes.recessionStarted:
        ctx.note('The economy has turned. Incumbency just became a liability.');
      case EventTypes.scandalExposed:
        ctx.elections.campaignMomentum =
            SimContext.clamp(ctx.elections.campaignMomentum - event.n('severity') ~/ 4, 0, 100);
      case EventTypes.factionSplit:
        ctx.elections.campaignMomentum = SimContext.clamp(ctx.elections.campaignMomentum - 12, 0, 100);
      case EventTypes.partyLeaderElected:
        ctx.parties.primarySupport = SimContext.clamp(ctx.parties.primarySupport + 10, 0, 100);
      case EventTypes.billPassed:
      case EventTypes.electionWon:
      case EventTypes.electionLost:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'campaign':
        final kind = args['kind'] as String? ?? 'doorstep';
        final costs = {'doorstep': 0, 'rally': 1500, 'ground': 3000, 'air': 6000};
        final gains = {'doorstep': 4, 'rally': 8, 'ground': 14, 'air': 22};
        final cost = costs[kind] ?? 0;
        if (ctx.persona.cash < cost) return true;
        ctx.persona.cash -= cost;
        ctx.elections.campaignMomentum = SimContext.clamp(
          ctx.elections.campaignMomentum + (gains[kind] ?? 4),
          0,
          100,
        );
        ctx.persona.stress = SimContext.clamp(ctx.persona.stress + (kind == 'air' ? 1 : 4), 0, 100);
        ctx.note('You campaigned: $kind.');
        return true;
      case 'setStrategy':
        ctx.elections.campaignStrategy = args['strategy'] as String? ?? 'grassroots';
        return true;
      case 'runElection':
        runGeneralElection(ctx, local: args['local'] == true);
        return true;
      default:
        return false;
    }
  }
}

class CalendarPhasesElection {
  static const int generalWeek = 41;
  static const int localWeek = 22;
}

class _ConstituencyOutcome {
  final double playerShare;
  final bool win;
  final String? rivalName;
  final double turnout;

  const _ConstituencyOutcome({
    required this.playerShare,
    required this.win,
    required this.rivalName,
    required this.turnout,
  });
}

/// Re-exported so tests can reason about cycles without importing Flutter.
const int kElectionCycle = GameClock.electionCycle;
