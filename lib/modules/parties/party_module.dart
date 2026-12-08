import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'party_state.dart';

/// Parties, factions, whips and leadership. The player's own party is the most
/// dangerous thing in the game.
class PartiesModule extends SimModule {
  @override
  String get id => 'parties';

  @override
  int get order => 25;

  @override
  Set<String> get interests => {
        EventTypes.billPassed,
        EventTypes.billFailed,
        EventTypes.electionHeld,
        EventTypes.electionWon,
        EventTypes.electionLost,
        EventTypes.scandalExposed,
        EventTypes.bribeAccepted,
        EventTypes.imprisoned,
        EventTypes.primaryHeld,
        EventTypes.yearEnded,
        EventTypes.whipIssued,
      };

  @override
  void onTick(SimContext ctx) {
    final parties = ctx.parties;
    final party = parties.playerParty;
    if (party == null) return;

    final fit = parties.ideologicalFit;
    for (final faction in party.factions) {
      final driftTarget = 45 + (fit - 50) * 0.5 + parties.discipline * 0.2;
      faction.loyalty = SimContext.clamp(
        faction.loyalty + ((driftTarget - faction.loyalty) / 12).round(),
        0,
        100,
      );
    }

    final standingTarget = ((fit * 0.7) + (ctx.legacy.billsPassed * 0.5) + 10).clamp(0, 100).round();
    parties.standing = SimContext.clamp(
      parties.standing + ((standingTarget - parties.standing) / 20).round(),
      0,
      100,
    );

    if (ctx.week == 20 && ctx.year % 4 == 2) _maybeLeadershipChallenge(ctx, party);
    if (ctx.week % 13 == 0) _factionPressure(ctx, party);

    for (final f in List<Faction>.from(party.factions)) {
      if (f.loyalty < 18 && f.size >= 15 && ctx.rng.chance(0.25)) {
        _split(ctx, party, f);
      }
    }
  }

  void _maybeLeadershipChallenge(SimContext ctx, Party party) {
    final leaderName = party.leaderName ?? 'the leader';
    final viable = ctx.parties.standing > 30 &&
        (ctx.persona.office.rank >= 4 || ctx.persona.fame > 30);
    if (!viable) {
      ctx.note('$leaderName faced no serious challenge this year.');
      return;
    }
    final id = 'lead_bid_${ctx.tick}';
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: 'The leadership question',
      body: 'Two factions have quietly asked whether you would stand against $leaderName.',
      expiresTick: ctx.tick + 3,
      options: [
        const CardOption(
          id: 'stand',
          label: 'Stand for the leadership',
          hint: 'High risk. Big reward.',
          outcome: 'You declared. The party machine went very quiet.',
          deltas: {'party.primary': 15, 'party.standing': -5, 'p.fame': 5},
          emits: [
            {'type': EventTypes.primaryHeld, 'contested': true},
          ],
        ),
        const CardOption(
          id: 'decline',
          label: 'Decline, for now',
          hint: 'Loyalty rewarded, ambition noted.',
          outcome: 'You said the timing was wrong. Everyone knew what that meant.',
          deltas: {'party.standing': 4, 'party.primary': 5, 'p.influence': 2},
        ),
      ],
    ));
  }

  void _factionPressure(SimContext ctx, Party party) {
    if (party.factions.isEmpty) return;
    final faction = ctx.rng.pick(party.factions);
    final id = 'faction_${ctx.tick}';
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: '${faction.name} wants assurances',
      body: 'The ${faction.name.toLowerCase()} caucus will support the next bill only if you '
          'publicly back their position. Their loyalty is at ${faction.loyalty}.',
      expiresTick: ctx.tick + 3,
      options: [
        CardOption(
          id: 'back',
          label: 'Back them',
          hint: 'Faction loyalty up, others jealous.',
          outcome: 'You gave the caucus its soundbite. They will remember it at the next ballot.',
          deltas: {'faction.${faction.id}.loyalty': 14, 'party.standing': 2, 'p.integrity': 2},
        ),
        const CardOption(
          id: 'refuse',
          label: 'Stay neutral',
          hint: 'Faction loyalty down, discipline up.',
          outcome: 'You offered a committee review instead of a promise. Nobody was fooled.',
          deltas: {'party.discipline': 3, 'party.standing': -1},
          emits: [
            {'type': EventTypes.whipIssued, 'kind': 'neutral'},
          ],
        ),
        CardOption(
          id: 'leak',
          label: 'Leak their demands to the press',
          hint: 'Weakens the faction, hurts the party.',
          outcome: 'The demands were on the front page by morning. So was your involvement.',
          deltas: {'p.notoriety': 6, 'party.standing': -4, 'media.press': 3},
          emits: [
            {'type': EventTypes.scandalExposed, 'severity': 10, 'title': 'Faction leak', 'leak': true},
          ],
        ),
      ],
    ));
  }

  void _split(SimContext ctx, Party party, Faction faction) {
    if (party.factions.length < 2) return;
    final newId = ctx.newId('party');
    final movedSeats = (party.seats * faction.size / 100).round().clamp(0, party.seats);
    final newParty = Party(
      id: newId,
      name: '${faction.name} Alliance',
      abbrev: '${faction.name.substring(0, 2).toUpperCase()}A',
      ideology: faction.ideology,
      seats: movedSeats,
      support: (party.support * faction.size / 130).round().clamp(0, 100),
      factions: [
        Faction(
          id: '${newId}_core',
          name: 'Founders',
          ideology: faction.ideology,
          loyalty: 80,
          size: 100,
        ),
      ],
      leaderName: faction.name,
    );
    ctx.parties.parties.add(newParty);
    party.seats -= movedSeats;
    party.factions.removeWhere((f) => f.id == faction.id);
    final share = party.support;
    party.support = (share - newParty.support).clamp(0, 100);
    ctx.emit(EventTypes.factionSplit, data: {
      'partyId': party.id,
      'newPartyId': newId,
      'newPartyName': newParty.name,
      'seats': movedSeats,
    });
    ctx.note('${faction.name} walked out of ${party.name} and formed ${newParty.name}.',
        cause: 'faction loyalty collapsed');
    ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + 8, 0, 100);
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final parties = ctx.parties;
    switch (event.type) {
      case EventTypes.billPassed:
      case EventTypes.billFailed:
        final vote = event.str('playerVote');
        if (vote == 'for' && event.type == EventTypes.billPassed) {
          parties.standing = SimContext.clamp(parties.standing + 3, 0, 100);
        } else if (vote == 'against' && event.type == EventTypes.billPassed) {
          parties.standing = SimContext.clamp(parties.standing - 5, 0, 100);
        } else if (vote == 'abstain') {
          parties.standing = SimContext.clamp(parties.standing - 1, 0, 100);
        }
      case EventTypes.electionHeld:
        final seats = event.data['seatsByParty'];
        if (seats is Map) {
          for (final p in parties.parties) {
            final value = seats[p.id];
            if (value is num) p.seats = value.toInt();
          }
          parties.parties.sort((a, b) => b.seats.compareTo(a.seats));
        }
      case EventTypes.scandalExposed:
        parties.standing = SimContext.clamp(
          parties.standing - (event.n('severity') ~/ 5) - 1,
          0,
          100,
        );
      case EventTypes.bribeAccepted:
        parties.standing = SimContext.clamp(parties.standing - 2, 0, 100);
      case EventTypes.imprisoned:
        parties.standing = SimContext.clamp(parties.standing - 35, 0, 100);
        parties.isLeader = false;
        parties.playerParty?.leaderNpcId = null;
      case EventTypes.primaryHeld:
        _resolvePrimary(ctx);
      case EventTypes.whipIssued:
        parties.discipline = SimContext.clamp(parties.discipline + 2, 0, 100);
      case EventTypes.yearEnded:
        parties.primarySupport = SimContext.clamp(parties.primarySupport - 3, 0, 100);
    }
  }

  void _resolvePrimary(SimContext ctx) {
    final parties = ctx.parties;
    final party = parties.playerParty;
    if (party == null || !party.leaderNpcId.isNullOrEmpty()) return;
    final score = parties.primarySupport +
        parties.standing ~/ 3 +
        ctx.persona.charisma ~/ 4 +
        (ctx.persona.fame ~/ 5) +
        ctx.rng.range(-8, 8);
    final needed = 45;
    if (score >= needed) {
      parties.isLeader = true;
      party.leaderName = ctx.persona.name;
      party.leaderNpcId = 'player';
      ctx.emit(EventTypes.partyLeaderElected, data: {'partyId': party.id, 'party': party.name});
      ctx.emit(EventTypes.promotionGained, data: {'to': 'partyLeader'});
      ctx.legacy.score += 12;
      ctx.note('You are leader of ${party.name}.', cause: 'won the leadership ballot');
    } else {
      parties.primarySupport = SimContext.clamp(parties.primarySupport + 5, 0, 100);
      ctx.persona.mentalHealth = SimContext.clamp(ctx.persona.mentalHealth - 8, 0, 100);
      ctx.note('You lost the leadership ballot $score to $needed. The wound stays open.',
          cause: 'primary defeat');
      ctx.emit(EventTypes.electionLost, data: {'kind': 'primary'});
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    final party = ctx.parties.playerParty;
    if (party == null) return false;
    switch (action) {
      case 'wooFaction':
        final faction = party.factionById(args['factionId'] as String? ?? '');
        if (faction == null || ctx.persona.influence < 2) return true;
        ctx.persona.influence -= 2;
        faction.loyalty = SimContext.clamp(faction.loyalty + 6, 0, 100);
        ctx.parties.standing = SimContext.clamp(ctx.parties.standing + 1, 0, 100);
        ctx.note('You spent an evening with ${faction.name}.');
        return true;
      case 'toeLine':
        ctx.parties.discipline = SimContext.clamp(ctx.parties.discipline + 3, 0, 100);
        ctx.parties.standing = SimContext.clamp(ctx.parties.standing + 2, 0, 100);
        ctx.persona.integrity = SimContext.clamp(ctx.persona.integrity + 1, 0, 100);
        ctx.note('You voted the line. Again.');
        return true;
      case 'leadershipBid':
        ctx.emit(EventTypes.primaryHeld, data: {'contested': true});
        return true;
      default:
        return false;
    }
  }
}

extension on String? {
  bool isNullOrEmpty() => this == null || this!.isEmpty;
}
