import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import 'people_state.dart';

/// Life-like public figures.
///
/// Every named person has an identity, a goal and a memory. They climb, scheme,
/// marry, gossip, get sick and die on their own schedule. Their opinion of the
/// player is not a number that drifts: it is the sum of what the player did to
/// them, remembered with the year it happened.
class PeopleModule extends SimModule {
  @override
  String get id => 'people';

  @override
  int get order => 22;

  @override
  Set<String> get interests => {
        EventTypes.billPassed,
        EventTypes.billFailed,
        EventTypes.scandalExposed,
        EventTypes.electionWon,
        EventTypes.electionLost,
        EventTypes.electionHeld,
        EventTypes.appointed,
        EventTypes.bribeAccepted,
        EventTypes.bribeRefused,
        EventTypes.imprisoned,
        EventTypes.partyLeaderElected,
        EventTypes.leakPublished,
        EventTypes.personFavour,
        EventTypes.personThreat,
        EventTypes.personEndorsement,
        EventTypes.coalitionFormed,
        EventTypes.billProposed,
        EventTypes.voteTraded,
        EventTypes.clauseBuried,
      };

  @override
  void onTick(SimContext ctx) {
    final people = ctx.people;
    if (people.living.isEmpty) return;

    for (final person in people.living) {
      if (person.retired) continue;
      _drift(ctx, person);
      if (!person.alive) continue;
      if (ctx.week % 4 == 1) _pursueGoal(ctx, person);
    }

    if (ctx.week % 3 == 0) _gossipRound(ctx);

    if (ctx.week == 1) _passYear(ctx);

    if (ctx.state.clock.isCampaignSeason && ctx.week % 4 == 0) _campaignCard(ctx);

    if (ctx.week % 11 == 0) _offerPersonCard(ctx);
  }

  void _drift(SimContext ctx, Person person) {
    // Opinions fade toward the middle unless something keeps them warm.
    final idle = ctx.tick - person.lastActedTick;
    if (idle > 30) {
      if (person.opinion > 0) person.opinion -= 1;
      if (person.opinion < 0) person.opinion += 1;
    }
    if (person.health < 30 && ctx.rng.chance(0.02)) {
      person.health = SimContext.clamp(person.health - 8, 0, 100);
      if (person.health == 0) {
        _die(ctx, person, 'long illness');
      } else {
        ctx.emit(EventTypes.personIllness, data: {'personId': person.id, 'name': person.name});
        ctx.note('${person.name} is ill. The office is already whispering about a successor.',
            cause: 'health');
      }
    }
  }

  void _pursueGoal(SimContext ctx, Person person) {
    person.lastActedTick = ctx.tick;
    final ambition = person.ambition.toLowerCase();
    var step = 4 + person.power ~/ 20;

    if (ambition.contains('seat') ||
        ambition.contains('ministry') ||
        ambition.contains('leadership') ||
        ambition.contains('mayor')) {
      step += (ctx.parties.standing < 40 && person.partyId == ctx.parties.playerPartyId) ? 5 : 0;
      if (ctx.state.media.scandalPressure > 30) step -= 2;
    } else if (ambition.contains('revenge') || ambition.contains('ruin')) {
      step = 6 + person.threat ~/ 15;
    } else if (ambition.contains('family') || ambition.contains('quiet')) {
      step += 2;
    }

    person.goalProgress = SimContext.clamp(person.goalProgress + step, 0, 100);
    if (person.goalProgress < 100) return;
    person.goalProgress = 0;

    if (ambition.contains('revenge') || ambition.contains('ruin')) {
      _revenge(ctx, person);
    } else if (ambition.contains('family') || ambition.contains('quiet')) {
      _familyLife(ctx, person);
    } else if (ambition.contains('money') || ambition.contains('fortune')) {
      person.wealth = SimContext.clamp(person.wealth + 8, 0, 100);
      person.power = SimContext.clamp(person.power + 2, 0, 100);
      ctx.note('${person.name} closed a deal. Nobody can prove what it was.',
          cause: 'ambition: money');
    } else {
      _climb(ctx, person);
    }
  }

  void _climb(SimContext ctx, Person person) {
    if (person.rank >= 6) {
      person.retired = true;
      ctx.emit(EventTypes.personRetired, data: {'personId': person.id, 'name': person.name});
      ctx.note('${person.name} announced that he is leaving public life.',
          cause: 'retirement after a long career');
      return;
    }
    final gate = ctx.rng.chance(0.55 + person.power / 400);
    if (!gate) {
      person.opinion = SimContext.clamp(person.opinion - 4, -100, 100);
      person.remember(MemoryEntry(
        year: ctx.year,
        week: ctx.week,
        text: 'He blamed the whips for blocking his promotion, and your name came up.',
        delta: -4,
        kind: 'setback',
      ));
      ctx.emit(EventTypes.personSetback, data: {'personId': person.id, 'name': person.name});
      return;
    }
    person.rank = SimContext.clamp(person.rank + 1, 0, 6);
    person.career = careerTitle(person.rank, person.partyId == ctx.parties.playerPartyId);
    person.power = SimContext.clamp(person.power + 12, 0, 100);
    person.fame = SimContext.clamp(person.fame + 6, 0, 100);
    person.threat = SimContext.clamp(person.threat + 6, 0, 100);
    ctx.people.rises += 1;
    ctx.emit(EventTypes.personPromoted, data: {
      'personId': person.id,
      'name': person.name,
      'rank': person.rank,
      'career': person.career,
    });
    ctx.note('${person.name} is now ${person.career.toLowerCase()}.',
        cause: 'ambition: ${person.ambition.toLowerCase()}');

    if (person.rank >= 4 && person.opinion < 0) {
      ctx.emit(EventTypes.personUltimatum, data: {
        'personId': person.id,
        'name': person.name,
        'demand': 'a post in your office',
      });
      ctx.note('${person.name} has the votes to make trouble, and knows it.');
    }
    if (person.partyId == ctx.parties.playerPartyId && person.rank >= 3) {
      ctx.parties.primarySupport = SimContext.clamp(ctx.parties.primarySupport - 3, 0, 100);
    }
  }

  void _revenge(SimContext ctx, Person person) {
    final papers = ctx.rng.chance(0.5);
    if (papers) {
      ctx.emit(EventTypes.personLeak, data: {
        'personId': person.id,
        'name': person.name,
        'title': '${person.name} briefs against you',
      });
      ctx.emit(EventTypes.scandalExposed, data: {
        'severity': 8 + person.threat ~/ 8,
        'title': 'A briefing from ${person.name}',
        'leak': true,
      });
      ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + 6, 0, 100);
      ctx.note('${person.name} gave a folder to a friendly reporter.', cause: 'revenge');
    } else {
      ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 3, 0, 100);
      ctx.note('${person.name} ran a whisper campaign against you in the tea room.',
          cause: 'revenge');
    }
    person.lastActedTick = ctx.tick;
    _attackBond(ctx, person);
  }

  void _attackBond(SimContext ctx, Person person) {
    // A revenge run turns their allies against the player's camp too.
    for (final entry in person.bonds.entries) {
      if (entry.value < 30) continue;
      final ally = ctx.people.byId(entry.key);
      if (ally == null || !ally.alive) continue;
      ally.opinion = SimContext.clamp(ally.opinion - 8, -100, 100);
      ally.remember(MemoryEntry(
        year: ctx.year,
        week: ctx.week,
        text: 'He heard about your feud with ${person.name} from ${person.name} himself.',
        delta: -6,
        kind: 'gossip',
      ));
    }
  }

  void _familyLife(SimContext ctx, Person person) {
    if (person.family.isEmpty && ctx.rng.chance(0.6)) {
      final partner = _pickPartner(ctx, person);
      if (partner != null) {
        person.family[partner.id] = 'spouse';
        partner.family[person.id] = 'spouse';
        person.bonds[partner.id] = 80;
        partner.bonds[person.id] = 80;
        ctx.people.weddings += 1;
        ctx.emit(EventTypes.personMarried, data: {
          'personId': person.id,
          'partnerId': partner.id,
          'name': person.name,
          'partner': partner.name,
        });
        ctx.note('${person.name} married ${partner.name}. Half the party was at the reception.',
            cause: 'ambition: family');
        return;
      }
    }
    person.wealth = SimContext.clamp(person.wealth + 3, 0, 100);
    person.health = SimContext.clamp(person.health + 4, 0, 100);
    ctx.note('${person.name} took a quieter life: a garden, a dog, and no more late votes.',
        cause: 'family');
  }

  Person? _pickPartner(SimContext ctx, Person person) {
    final pool = ctx.people.living
        .where((p) => p.id != person.id && p.partyId == person.partyId)
        .toList();
    return ctx.rng.pickOrNull(pool);
  }

  void _die(SimContext ctx, Person person, String cause) {
    person.alive = false;
    person.health = 0;
    ctx.people.deaths += 1;
    ctx.emit(EventTypes.personDied, data: {
      'personId': person.id,
      'name': person.name,
      'age': person.age(ctx.year),
      'cause': cause,
    });
    ctx.note('${person.name} died at ${person.age(ctx.year)}. The seat is already being discussed.',
        cause: cause);
    if (person.rank >= 3) {
      ctx.emit(EventTypes.byElectionCalled, data: {'reason': 'death of ${person.name}'});
    }
    if (person.opinion < -35) {
      ctx.persona.approval = SimContext.clamp(ctx.persona.approval + 2, 0, 100);
    }
  }

  void _passYear(SimContext ctx) {
    for (final person in ctx.people.people) {
      if (!person.alive) continue;
      final age = person.age(ctx.year);
      if (!person.retired) person.health = SimContext.clamp(person.health - 1, 0, 100);
      final deathChance = age < 55
          ? 0.002
          : age < 70
              ? 0.011
              : age < 80
                  ? 0.032
                  : 0.09;
      if (ctx.rng.chance(deathChance)) _die(ctx, person, 'age');
      if (person.rank >= 2 && age > 78 && !person.retired && ctx.rng.chance(0.3)) {
        person.retired = true;
        ctx.emit(EventTypes.personRetired, data: {'personId': person.id, 'name': person.name});
      }
    }
    // New people enter politics as others leave, so the cast never runs dry.
    while (ctx.people.living.length < 12) {
      final fresh = _newcomer(ctx);
      if (fresh == null) break;
      ctx.people.people.add(fresh);
    }
  }

  Person? _newcomer(SimContext ctx) {
    final index = ctx.people.people.length;
    final first = ctx.rng.pick(const ['Nadia', 'Ernst', 'Priya', 'Milo', 'Selin', 'Otto', 'Rosa', 'Teo', 'Ada', 'Bram', 'Iris', 'Kemal']);
    final last = ctx.rng.pick(const ['Voss', 'Adeyemi', 'Kaur', 'Berg', 'Tamm', 'Rowe', 'Ferreira', 'Lund']);
    final party = ctx.parties.parties.isEmpty ? null : ctx.rng.pick(ctx.parties.parties);
    return Person(
      id: 'person_new_${ctx.year}_$index',
      name: '$first $last',
      birthYear: ctx.year - ctx.rng.range(26, 48),
      background: ctx.rng.pick(const ['Union researcher', 'Think tank analyst', 'Local journalist', 'Party staffer', 'Small business owner', 'Lawyer']),
      partyId: party?.id ?? 'unity',
      career: 'New candidate',
      rank: 0,
      ambition: ctx.rng.pick(const ['A seat of my own', 'A ministry', 'The leadership', 'A quiet life and a safe seat', 'Money and a knighthood', 'Revenge on the old guard']),
      goal: 'Find a seat to fight',
      power: ctx.rng.range(12, 28),
      wealth: ctx.rng.range(10, 45),
      fame: ctx.rng.range(2, 12),
      threat: ctx.rng.range(8, 24),
      opinion: ctx.rng.range(-10, 15),
      traits: [ctx.rng.pick(const ['Telegenic', 'Patient', 'Ruthless', 'Charming', 'Grumpy', 'Paranoid'])],
      secret: ctx.rng.pick(const [
        'A conviction for a protest in her student days.',
        'A loan from a developer that was never declared.',
        'A second family in another city.',
        'A leaked memo he wrote about the leader.',
      ]),
    );
  }

  /// People gossip about the player. Reputation travels through the network
  /// before the press ever writes a word.
  void _gossipRound(SimContext ctx) {
    final people = ctx.people.living.where((p) => !p.retired).toList();
    if (people.length < 2) return;
    final speaker = ctx.rng.pick(people);
    final listener = ctx.rng.pick(people.where((p) => p.id != speaker.id).toList());
    final aboutPlayer = ctx.rng.chance(0.65);
    final tone = speaker.opinion >= 25
        ? 'good'
        : speaker.opinion <= -25
            ? 'bad'
            : 'mixed';
    final text = aboutPlayer
        ? switch (tone) {
            'good' => '${speaker.name} told ${listener.name} that you are the only one in the building who keeps his word.',
            'bad' => '${speaker.name} told ${listener.name} that you cannot be trusted with a vote, let alone a ministry.',
            _ => '${speaker.name} and ${listener.name} agreed that nobody knows what you actually stand for.',
          }
        : switch (ctx.rng.range(0, 2)) {
            0 => '${speaker.name} and ${listener.name} were seen leaving the same restaurant, twice.',
            1 => '${speaker.name} is said to be collecting names for a challenge to the leader.',
            _ => '${speaker.name} told ${listener.name} that the ${ctx.state.parties.playerParty?.abbrev ?? 'party'} is finished.',
          };
    final effect = tone == 'bad' ? -5 : (tone == 'good' ? 4 : -1);
    listener.opinion = SimContext.clamp(listener.opinion + effect, -100, 100);
    listener.remember(MemoryEntry(
      year: ctx.year,
      week: ctx.week,
      text: 'He heard about you from ${speaker.name}.',
      delta: effect,
      kind: 'gossip',
    ));
    ctx.people.gossip.add(Gossip(
      year: ctx.year,
      week: ctx.week,
      text: text,
      carriers: [speaker.id, listener.id],
    ));
    if (ctx.people.gossip.length >= 10) ctx.unlock('gossip', 'The talk of the town');
    if (ctx.people.gossip.length > 40) {
      ctx.people.gossip.removeRange(0, ctx.people.gossip.length - 40);
    }
    ctx.emit(EventTypes.gossipSpread, data: {
      'text': text,
      'from': speaker.id,
      'to': listener.id,
      'delta': effect,
    });
  }

  void _campaignCard(SimContext ctx) {
    final enemies = ctx.people.enemies.where((p) => p.power > 35).toList();
    if (enemies.isEmpty) return;
    final rival = enemies.first;
    if (ctx.state.pendingCards.length >= 3) return;
    ctx.offerCard(DecisionCard(
      id: 'ppl_camp_${ctx.tick}',
      module: id,
      category: 'politics',
      title: '${rival.name} is on the other side of the hall',
      body: 'Your rival has a better microphone and a worse temper. The hall is full of people '
          'who will decide this seat, and they are watching which of you looks calmer.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'ignore',
          label: 'Ignore the bait and talk policy',
          hint: 'Safe. Momentum holds.',
          outcome: 'You answered a question about buses for four minutes. It worked.',
          deltas: {'p.stress': -2},
          emits: [
            {'type': EventTypes.campaignEvent, 'kind': 'debate', 'gain': 3},
          ],
        ),
        CardOption(
          id: 'hit',
          label: 'Hit back hard',
          hint: 'Momentum up now, his memory of it lasts.',
          outcome: 'You said the line everyone will quote. ${rival.name} wrote it down.',
          deltas: {'p.fame': 1, 'media.heat': 3},
          emits: [
            {'type': EventTypes.personThreat, 'personId': rival.id, 'delta': -18},
            {'type': EventTypes.campaignEvent, 'kind': 'gaffe', 'gain': 6},
          ],
        ),
        CardOption(
          id: 'court',
          label: 'Offer him a deal after the event',
          hint: 'Costs influence. A rival becomes a contact.',
          outcome: 'You offered him a committee. He did not say no.',
          deltas: {'p.influence': -2},
          requires: const {'influence': 2},
          emits: [
            {'type': EventTypes.personFavour, 'personId': rival.id, 'delta': 22},
          ],
        ),
      ],
    ));
  }

  void _offerPersonCard(SimContext ctx) {
    final living = ctx.people.living.where((p) => !p.retired).toList();
    if (living.isEmpty || ctx.state.pendingCards.length >= 3) return;
    final person = ctx.rng.pick(living);
    final id = 'ppl_${ctx.tick}';
    if (person.opinion <= -30) {
      ctx.offerCard(DecisionCard(
        id: id,
        module: this.id,
        category: 'politics',
        title: '${person.name} wants a word',
        body: 'He remembers exactly what you did. He has a folder, a friendly editor and a '
            'question he wants answered in public: "${person.strongestMemory?.text ?? 'Do you remember what you promised me?'}"',
        expiresTick: ctx.tick + 2,
        options: [
          CardOption(
            id: 'apologise',
            label: 'Apologise, publicly',
            hint: 'Costs standing, buys peace.',
            outcome: 'You said sorry on the record. He looked almost disappointed.',
            deltas: {'party.standing': -2, 'p.integrity': 2},
            emits: [
              {'type': EventTypes.personFavour, 'personId': person.id, 'delta': 18},
            ],
          ),
          CardOption(
            id: 'buy',
            label: 'Find him a paid post',
            hint: 'Four thousand and some cronyism.',
            outcome: 'He took the consultancy. The folder went in a drawer.',
            deltas: {'p.cash': -4000, 'patron.cronyism': 4},
            requires: const {'cash': 4000},
            emits: [
              {'type': EventTypes.personFavour, 'personId': person.id, 'delta': 26},
            ],
          ),
          const CardOption(
            id: 'defy',
            label: 'Dare him to publish',
            hint: 'Free. He will.',
            outcome: 'He published on Friday. The weekend was loud.',
            deltas: {'p.stress': 8, 'p.fame': 2, 'media.heat': 6},
            emits: [
              {'type': EventTypes.scandalExposed, 'severity': 12, 'title': 'Old promises, new questions'},
            ],
          ),
        ],
      ));
      return;
    }
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: '${person.name} has an idea',
      body: '${person.name}, ${person.career.toLowerCase()}, wants your backing for '
          '"${person.ambition.toLowerCase()}". He is offering his network in return, and he is '
          'careful to say he will remember either answer.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'back',
          label: 'Back him openly',
          hint: 'Costs influence, gains an ally.',
          outcome: 'You made the call. He will not forget it.',
          deltas: {'p.influence': -2},
          requires: const {'influence': 2},
          emits: [
            {'type': EventTypes.personFavour, 'personId': person.id, 'delta': 24},
          ],
        ),
        CardOption(
          id: 'warm',
          label: 'Say something friendly, commit to nothing',
          hint: 'No cost, small gain.',
          outcome: 'You said the right words. He has heard them before.',
          deltas: {'p.stress': 1},
          emits: [
            {'type': EventTypes.personFavour, 'personId': person.id, 'delta': 6},
          ],
        ),
        CardOption(
          id: 'refuse',
          label: 'Tell him to wait his turn',
          hint: 'Saves influence. He remembers.',
          outcome: 'He thanked you and left. The door was quiet.',
          deltas: {'party.standing': 1},
          emits: [
            {'type': EventTypes.personThreat, 'personId': person.id, 'delta': -16},
          ],
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final people = ctx.people;
    switch (event.type) {
      case EventTypes.billPassed:
        _remember(ctx, event.str('title'), 'You passed ${event.str('title')}.', 6, alliesOnly: true);
        _remember(ctx, event.str('title'), 'You pushed through ${event.str('title')}.', -4,
            alliesOnly: false);
      case EventTypes.billFailed:
        _remember(ctx, event.str('title'), 'You killed ${event.str('title')}.', -8,
            alliesOnly: false);
      case EventTypes.scandalExposed:
        final severity = event.n('severity').toInt();
        for (final person in people.living) {
          final delta = person.opinion >= 20
              ? -(2 + severity ~/ 12)
              : (person.opinion <= -20 ? 2 : 0);
          if (delta == 0) continue;
          person.opinion = SimContext.clamp(person.opinion + delta, -100, 100);
          person.remember(MemoryEntry(
            year: ctx.year,
            week: ctx.week,
            text: 'He read about the ${event.str('title').toLowerCase()} scandal.',
            delta: delta,
            kind: 'scandal',
          ));
        }
      case EventTypes.electionWon:
        for (final person in people.living) {
          final delta = person.partyId == ctx.parties.playerPartyId ? 5 : -3;
          person.opinion = SimContext.clamp(person.opinion + delta, -100, 100);
        }
      case EventTypes.electionLost:
        for (final person in people.living) {
          if (person.partyId == ctx.parties.playerPartyId && person.rank >= 3) {
            person.opinion = SimContext.clamp(person.opinion - 6, -100, 100);
            person.goalProgress = SimContext.clamp(person.goalProgress + 10, 0, 100);
          }
        }
      case EventTypes.appointed:
        final id = event.str('npcId');
        final person = people.byId(id);
        if (person != null) {
          person.opinion = SimContext.clamp(person.opinion + 12, -100, 100);
          person.power = SimContext.clamp(person.power + 4, 0, 100);
          person.remember(MemoryEntry(
            year: ctx.year,
            week: ctx.week,
            text: 'You gave him the job.',
            delta: 12,
            kind: 'job',
          ));
        }
        for (final other in people.living) {
          if (other.id == id) continue;
          if (other.partyId == ctx.parties.playerPartyId) {
            other.opinion = SimContext.clamp(other.opinion - 2, -100, 100);
          }
        }
      case EventTypes.bribeAccepted:
        for (final person in people.living) {
          if (person.opinion < 0) {
            person.opinion = SimContext.clamp(person.opinion - 4, -100, 100);
            person.remember(MemoryEntry(
              year: ctx.year,
              week: ctx.week,
              text: 'He knows about the envelope.',
              delta: -4,
              kind: 'corruption',
            ));
          }
        }
      case EventTypes.personFavour:
        _applyPersonEvent(ctx, event, 1);
      case EventTypes.personThreat:
        _applyPersonEvent(ctx, event, -1);
      case EventTypes.personEndorsement:
        _applyPersonEvent(ctx, event, 1);
      case EventTypes.partyLeaderElected:
        for (final person in people.living) {
          if (person.id == 'person_leader') continue;
          if (person.ambition.toLowerCase().contains('leadership')) {
            person.goalProgress = SimContext.clamp(person.goalProgress + 20, 0, 100);
            person.opinion = SimContext.clamp(person.opinion - 8, -100, 100);
          }
        }
      case EventTypes.billProposed:
        final sponsor = people.byId(event.str('sponsorPersonId'));
        if (sponsor == null) break;
        sponsor.goalProgress = SimContext.clamp(sponsor.goalProgress + 8, 0, 100);
        sponsor.fame = SimContext.clamp(sponsor.fame + 2, 0, 100);
        sponsor.remember(MemoryEntry(
          year: ctx.year,
          week: ctx.week,
          text: 'He put his name on ${event.str('title')}.',
          delta: 0,
          kind: 'bill',
        ));
      case EventTypes.voteTraded:
        final trader = people.byId(event.str('personId'));
        if (trader == null) break;
        people.gossip.add(Gossip(
          year: ctx.year,
          week: ctx.week,
          text: '${trader.name} was seen leaving your office with a promise.',
          carriers: [trader.id],
        ));
      case EventTypes.clauseBuried:
        final burier = people.byId(event.str('personId'));
        if (burier == null) break;
        burier.opinion = SimContext.clamp(burier.opinion + 4, -100, 100);
        for (final ally in people.living) {
          if (ally.id == burier.id || ally.opinion < 20) continue;
          ally.opinion = SimContext.clamp(ally.opinion - 2, -100, 100);
        }
      case EventTypes.coalitionFormed:
        people.rises += 0;
    }
  }

  void _applyPersonEvent(SimContext ctx, SimEvent event, int sign) {
    final person = ctx.people.byId(event.str('personId'));
    if (person == null || !person.alive) return;
    final delta = (event.n('delta') == 0 ? 10 : event.n('delta')).toInt() * sign;
    person.opinion = SimContext.clamp(person.opinion + delta, -100, 100);
    final hostile = sign < 0;
    person.threat = SimContext.clamp(person.threat + (hostile ? 4 : 0), 0, 100);
    if (hostile && person.opinion < -45) {
      person.ambition = 'Revenge on the player';
      person.goal = 'Find the thing that ends your career';
    }
    if (!hostile && person.opinion > 45 && person.ambition.toLowerCase().contains('revenge')) {
      person.ambition = 'A ministry of my own';
      person.goal = 'Wait for the call';
    }
    person.remember(MemoryEntry(
      year: ctx.year,
      week: ctx.week,
      text: hostile ? 'You crossed him in public.' : 'You did him a favour.',
      delta: delta,
      kind: 'act',
    ));
  }

  void _remember(
    SimContext ctx,
    String about,
    String text,
    int delta, {
    required bool alliesOnly,
  }) {
    for (final person in ctx.people.living) {
      final friendly = person.partyId == ctx.parties.playerPartyId || person.opinion >= 20;
      if (alliesOnly ? !friendly : friendly) continue;
      person.opinion = SimContext.clamp(person.opinion + delta, -100, 100);
      person.remember(MemoryEntry(
        year: ctx.year,
        week: ctx.week,
        text: text,
        delta: delta,
        kind: 'bill',
      ));
      ctx.people.gossip.add(Gossip(
        year: ctx.year,
        week: ctx.week,
        text: '${person.name} is still talking about $about.',
        carriers: [person.id],
      ));
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    final person = ctx.people.byId(args['personId'] as String?);
    if (action == 'personAct') {
      if (person == null || !person.alive) return true;
      final kind = args['kind'] as String? ?? 'talk';
      person.lastActedTick = ctx.tick;
      switch (kind) {
        case 'talk':
          person.opinion = SimContext.clamp(person.opinion + 3, -100, 100);
          person.remember(MemoryEntry(
            year: ctx.year,
            week: ctx.week,
            text: 'You called him for no reason but the relationship.',
            delta: 3,
            kind: 'act',
          ));
          ctx.note('You called ${person.name}.');
        case 'favour':
          if (ctx.persona.influence < 2) return true;
          ctx.persona.influence -= 2;
          ctx.persona.cash -= 500;
          person.opinion = SimContext.clamp(person.opinion + 14, -100, 100);
          person.remember(MemoryEntry(
            year: ctx.year,
            week: ctx.week,
            text: 'You paid for his son\'s school fees and never mentioned it again.',
            delta: 14,
            kind: 'favour',
          ));
          ctx.note('You did ${person.name} a favour.', cause: 'patronage');
          ctx.emit(EventTypes.personFavour, data: {'personId': person.id, 'delta': 14});
        case 'confront':
          person.opinion = SimContext.clamp(person.opinion - 10, -100, 100);
          person.threat = SimContext.clamp(person.threat + 6, 0, 100);
          ctx.persona.ruthlessness = SimContext.clamp(ctx.persona.ruthlessness + 1, 0, 100);
          ctx.note('You told ${person.name} exactly what you thought of him.');
          ctx.emit(EventTypes.personThreat, data: {'personId': person.id, 'delta': -10});
        case 'endorse':
          if (ctx.parties.standing < 10) return true;
          person.opinion = SimContext.clamp(person.opinion + 10, -100, 100);
          if (person.opinion < 0) return true;
          ctx.emit(EventTypes.personEndorsement, data: {
            'personId': person.id,
            'name': person.name,
          });
          ctx.note('${person.name} will say your name in public.');
      }
      return true;
    }
    if (action == 'personLeak') {
      if (person == null || !person.alive) return true;
      if (person.secretKnown == 0) {
        if (ctx.persona.influence < 1) {
          ctx.note('You need an intelligence contact to find the secret.');
          return true;
        }
        ctx.persona.influence -= 1;
        person.secretKnown = 1;
        ctx.note('A researcher found the file on ${person.name}.');
        return true;
      }
      ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 4, 0, 100);
      person.opinion = SimContext.clamp(person.opinion - 35, -100, 100);
      person.remember(MemoryEntry(
        year: ctx.year,
        week: ctx.week,
        text: 'You put his secret on the front page.',
        delta: -35,
        kind: 'betrayal',
      ));
      ctx.emit(EventTypes.personLeak, data: {
        'personId': person.id,
        'name': person.name,
        'title': 'The ${person.name} file',
      });
      ctx.emit(EventTypes.scandalExposed, data: {
        'severity': 16,
        'title': '${person.name} and the undeclared loan',
        'leak': true,
      });
      ctx.emit(EventTypes.leakPublished, data: {'title': 'The ${person.name} file'});
      return true;
    }
    return false;
  }
}

/// Career labels for each rung of the non-player ladder.
String careerTitle(int rank, bool sameParty) {
  return switch (rank) {
    0 => 'Party organiser',
    1 => 'Ward councillor',
    2 => 'Mayor',
    3 => 'Member of Parliament',
    4 => 'Minister',
    5 => 'Party leader',
    _ => 'President',
  };
}
