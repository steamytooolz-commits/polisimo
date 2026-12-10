import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../people/people_state.dart';
import 'cast_state.dart';

/// The living cast.
///
/// Every named person runs a small inner life: an ambition, a fear, traits, a
/// mood and a plan. Once a month one quarter of the cast scores a handful of
/// possible actions from their own motives and takes the best one. They marry,
/// fall out, scheme, move, help and threaten each other whether the player
/// watches or not. The inbox is where their decisions reach the player.
class CastModule extends SimModule {
  @override
  String get id => 'cast';

  @override
  int get order => 18;

  @override
  Set<String> get interests => {
        EventTypes.scandalExposed,
        EventTypes.bribeAccepted,
        EventTypes.crimeCommitted,
        EventTypes.plotExposed,
        EventTypes.electionWon,
        EventTypes.electionLost,
        EventTypes.imprisoned,
        EventTypes.lifeEnded,
      };

  static const _verbs = <String>[
    'court',
    'gossip',
    'scheme',
    'invest',
    'apply',
    'reconcile',
    'threaten',
    'leak',
    'move',
    'help',
  ];

  @override
  void onTick(SimContext ctx) {
    if (ctx.week % 4 == 1) {
      _motivePass(ctx, (ctx.week ~/ 4) % 4);
    }
    if (ctx.week % 3 == 2) _messageTopUp(ctx);
    _spreadSecrets(ctx);
    if (ctx.week == 1) _yearlyDirt(ctx);
  }

  // ---------------------------------------------------------------- motives

  void _motivePass(SimContext ctx, int quarter) {
    final living = ctx.people.living;
    for (var i = 0; i < living.length; i++) {
      if (i % 4 != quarter) continue;
      final person = living[i];
      if (person.planSteps > 0 && person.planStep < person.planSteps) {
        person.planStep += 1;
        if (person.planStep >= person.planSteps) _finishPlan(ctx, person);
        continue;
      }
      _choosePlan(ctx, person);
    }
  }

  void _choosePlan(SimContext ctx, Person person) {
    final candidates = _candidates(ctx, person);
    if (candidates.isEmpty) return;
    candidates.sort((a, b) => b.score.compareTo(a.score));
    final best = candidates.first;
    person
      ..planVerb = best.verb
      ..planTargetId = best.targetId
      ..planStep = 0
      ..planSteps = best.weeks;
    person.mood = SimContext.clamp(person.mood + (best.score > 0 ? 2 : -2), 0, 100);
  }

  List<_Candidate> _candidates(SimContext ctx, Person person) {
    final out = <_Candidate>[];
    final others = ctx.people.living.where((p) => p.id != person.id).toList();
    if (others.isEmpty) return out;

    for (final verb in _verbs) {
      final target = _targetFor(ctx, person, verb, others);
      var score = _ambitionFit(person, verb) + _traitFit(person, verb);
      score += _bondPull(person, verb, target);
      score += _needPull(person, verb);
      score -= _fearCost(person, verb);
      score += ctx.rng.range(-4, 5);
      if (verb == 'scheme' || verb == 'threaten') {
        score -= person.threat > 55 ? 0 : 8;
      }
      if (verb == 'court' && (person.family.isNotEmpty || person.age(ctx.year) < 18)) {
        score -= 40;
      }
      if (verb == 'apply' && person.age(ctx.year) < 20) score -= 30;
      if (verb == 'invest' && person.wealth < 12) score -= 20;
      if (verb == 'leak' && person.circle != 'press' && person.circle != 'politics') {
        score -= 12;
      }
      if (verb == 'help' && person.opinion < -20) score -= 25;
      if (verb == 'reconcile' && person.bonds.values.every((v) => v > -20)) score -= 8;
      out.add(_Candidate(
        verb: verb,
        targetId: target?.id,
        score: score,
        weeks: verb == 'apply' || verb == 'invest' ? 2 : 1,
      ));
    }
    return out;
  }

  int _ambitionFit(Person p, String verb) {
    const fit = <String, Map<String, int>>{
      'power': {'apply': 9, 'gossip': 4, 'scheme': 3, 'leak': 3},
      'wealth': {'invest': 10, 'scheme': 4, 'gossip': 1},
      'love': {'court': 11, 'reconcile': 3, 'move': 2},
      'family': {'court': 7, 'reconcile': 6, 'help': 4, 'move': 2},
      'revenge': {'scheme': 11, 'threaten': 8, 'leak': 6},
      'fame': {'gossip': 7, 'leak': 7, 'apply': 3},
      'safety': {'invest': 5, 'reconcile': 5, 'move': 4},
      'faith': {'help': 9, 'reconcile': 5},
      'justice': {'leak': 8, 'help': 5, 'threaten': 3},
      'chaos': {'scheme': 8, 'threaten': 7, 'move': 5},
    };
    return fit[p.ambitionKind]?[verb] ?? 0;
  }

  int _traitFit(Person p, String verb) {
    if (p.traitWeights.isEmpty) {
      // Older saves have labels but no weights: derive a stable small bias.
      var out = 0;
      for (final trait in p.traits) {
        final t = trait.toLowerCase();
        if (t.contains('ruthless') && (verb == 'scheme' || verb == 'threaten')) out += 4;
        if (t.contains('loyal') && (verb == 'help' || verb == 'reconcile')) out += 4;
        if (t.contains('charm') && (verb == 'court' || verb == 'gossip')) out += 4;
        if (t.contains('para') && verb == 'leak') out += 3;
        if (t.contains('generous') && verb == 'help') out += 4;
      }
      return out;
    }
    var out = 0;
    p.traitWeights.forEach((trait, weight) {
      final t = trait.toLowerCase();
      final likes = (t.contains('ruthless') && (verb == 'scheme' || verb == 'threaten')) ||
          (t.contains('loyal') && (verb == 'help' || verb == 'reconcile')) ||
          (t.contains('charm') && (verb == 'court' || verb == 'gossip')) ||
          (t.contains('ambitious') && (verb == 'apply' || verb == 'scheme')) ||
          (t.contains('para') && (verb == 'leak' || verb == 'move')) ||
          (t.contains('generous') && verb == 'help') ||
          (t.contains('patient') && (verb == 'invest' || verb == 'reconcile'));
      if (likes) out += weight;
    });
    return out;
  }

  int _bondPull(Person p, String verb, Person? target) {
    if (target == null) return 0;
    final bond = p.bonds[target.id] ?? 0;
    return switch (verb) {
      'help' || 'reconcile' || 'court' => bond ~/ 8,
      'scheme' || 'threaten' || 'leak' => -bond ~/ 7,
      'gossip' => (bond.abs() > 35 ? 3 : 0),
      _ => 0,
    };
  }

  int _needPull(Person p, String verb) {
    var out = 0;
    if (p.health < 40 && (verb == 'move' || verb == 'help')) out += 5;
    if (p.wealth < 25 && (verb == 'invest' || verb == 'scheme')) out += 5;
    if (p.mood < 35 && (verb == 'reconcile' || verb == 'move')) out += 4;
    if (p.power < 30 && verb == 'apply') out += 3;
    if (p.opinion > 45 && verb == 'help') out += 4;
    return out;
  }

  int _fearCost(Person p, String verb) {
    return switch (p.fearKind) {
      'violence' => (verb == 'threaten' || verb == 'scheme') ? 9 : 0,
      'disgrace' => (verb == 'leak' || verb == 'scheme') ? 7 : 0,
      'poverty' => (verb == 'invest' || verb == 'scheme') ? 4 : 0,
      'loneliness' => (verb == 'court' || verb == 'reconcile') ? 0 : 3,
      'irrelevance' => (verb == 'gossip' || verb == 'apply') ? 0 : 2,
      'death' => (verb == 'scheme' || verb == 'threaten') ? 6 : 0,
      _ => 0,
    };
  }

  Person? _targetFor(SimContext ctx, Person person, String verb, List<Person> others) {
    switch (verb) {
      case 'court':
        final pool = others
            .where((p) => p.family.isEmpty && p.age(ctx.year) >= 18 && p.alive)
            .toList();
        return pool.isEmpty ? null : ctx.rng.pick(pool);
      case 'help':
        return ctx.rng.pick(others);
      case 'scheme':
      case 'threaten':
      case 'leak':
        final hostile = person.bonds.entries.where((e) => e.value <= -20).toList();
        if (hostile.isNotEmpty) {
          final id = hostile[ctx.rng.range(0, hostile.length - 1)].key;
          return ctx.people.byId(id);
        }
        return ctx.rng.pick(others);
      case 'reconcile':
        final sour = person.bonds.entries.where((e) => e.value < 0).toList();
        if (sour.isEmpty) return ctx.rng.pick(others);
        return ctx.people.byId(sour[ctx.rng.range(0, sour.length - 1)].key);
      case 'move':
      case 'invest':
      case 'apply':
        return null;
      default:
        return ctx.rng.pick(others);
    }
  }

  // -------------------------------------------------------------- finishing

  void _finishPlan(SimContext ctx, Person person) {
    final target = ctx.people.byId(person.planTargetId);
    final verb = person.planVerb;
    person
      ..planVerb = ''
      ..planTargetId = null
      ..planStep = 0
      ..planSteps = 0;
    switch (verb) {
      case 'court':
        _court(ctx, person, target);
      case 'scheme':
        _scheme(ctx, person, target);
      case 'threaten':
        _threaten(ctx, person, target);
      case 'leak':
        _leak(ctx, person, target);
      case 'help':
        _help(ctx, person, target);
      case 'reconcile':
        _reconcile(ctx, person, target);
      case 'gossip':
        _gossip(ctx, person, target);
      case 'apply':
        _apply(ctx, person);
      case 'invest':
        _invest(ctx, person);
      case 'move':
        _move(ctx, person);
      default:
        break;
    }
  }

  void _court(SimContext ctx, Person person, Person? target) {
    if (target == null) return;
    final score = (person.mood + target.mood + (person.bonds[target.id] ?? 0)) ~/ 3;
    if (score > 52 && person.family.isEmpty && target.family.isEmpty) {
      person.family[target.id] = 'spouse';
      target.family[person.id] = 'spouse';
      person.bonds[target.id] = 82;
      target.bonds[person.id] = 82;
      person.mood = SimContext.clamp(person.mood + 14, 0, 100);
      target.mood = SimContext.clamp(target.mood + 14, 0, 100);
      ctx.people.weddings += 1;
      ctx.emit(EventTypes.castMarried, data: {
        'a': person.id,
        'b': target.id,
        'name': person.name,
        'partner': target.name,
      });
      ctx.note('$person.name married ${target.name}. The reception was small and the gossip was not.',
          cause: 'two people, one decision');
      if (person.opinion > 20 || target.opinion > 20) {
        _write(
          ctx,
          person,
          kind: 'invite',
          subject: 'A wedding, and you are on the list',
          body: 'You are invited to the wedding of $person.name and ${target.name} at the '
              'registry office in ${_place(ctx, person)}. $ctx.year. The invitation is '
              'handwritten, which is either a compliment or a warning.',
        );
      }
    } else {
      person.bonds[target.id] = SimContext.clamp((person.bonds[target.id] ?? 0) + 12, -100, 100);
      target.bonds[person.id] = SimContext.clamp((target.bonds[person.id] ?? 0) + 8, -100, 100);
      if (ctx.rng.chance(0.35)) {
        _write(
          ctx,
          person,
          kind: 'text',
          subject: 'A second date that did not happen',
          body: 'I asked ${target.name} to dinner in ${_place(ctx, target)}. They said they were '
              'busy for the next three weeks, which is a specific kind of answer. I am telling '
              'you because you are the only person who will not repeat it.',
        );
      }
    }
  }

  void _scheme(SimContext ctx, Person person, Person? target) {
    if (target == null) return;
    if (target.id == 'player') {
      _writeThreat(ctx, person);
      return;
    }
    final success = ctx.rng.chance(0.45 + person.threat / 250);
    if (success) {
      target.power = SimContext.clamp(target.power - ctx.rng.range(3, 9), 0, 100);
      target.mood = SimContext.clamp(target.mood - 10, 0, 100);
      target.bonds[person.id] = SimContext.clamp((target.bonds[person.id] ?? 0) - 18, -100, 100);
      person.bonds[target.id] = SimContext.clamp((person.bonds[target.id] ?? 0) - 10, -100, 100);
      final secret = Secret(
        id: 'secret_${ctx.tick}_${person.id}',
        subjectId: target.id,
        kind: 'scheme',
        text: '$person.name moved against ${target.name} in $ctx.year and kept the letter that proves it.',
        year: ctx.year,
        severity: 3,
        holderId: person.id,
        knownBy: [person.id],
        carrierTrail: [
          SecretCarrier(personId: person.id, year: ctx.year, week: ctx.week),
        ],
      );
      ctx.cast.addSecret(secret);
      person.secretIds.add(secret.id);
      ctx.cast.fallingsOut += 1;
      ctx.emit(EventTypes.castFellOut, data: {
        'a': person.id,
        'b': target.id,
        'reason': 'a quiet move in $ctx.year',
      });
      ctx.note('$person.name moved against ${target.name}. Nobody said a word in public.',
          cause: 'ambition: ${person.ambitionKind}');
      if (person.id == 'person_rival' || target.opinion > 30) {
        _write(
          ctx,
          person,
          kind: 'note',
          subject: 'What I did in $ctx.year',
          body: 'I did something to ${target.name} and I am not sorry. You will hear a version of '
              'it from someone in ${_place(ctx, person)}. Hear mine first: they were in my way.',
        );
      }
    } else {
      target.bonds[person.id] = SimContext.clamp((target.bonds[person.id] ?? 0) - 30, -100, 100);
      person.opinion = SimContext.clamp(person.opinion - 4, -100, 100);
      ctx.cast.fallingsOut += 1;
      ctx.emit(EventTypes.castFellOut, data: {
        'a': person.id,
        'b': target.id,
        'reason': 'a failed scheme',
      });
      ctx.note('$person.name tried to move against ${target.name} and was caught doing it.',
          cause: 'a plan that did not hold');
    }
  }

  void _writeThreat(SimContext ctx, Person person) {
    person.threat = SimContext.clamp(person.threat + 5, 0, 100);
    _write(
      ctx,
      person,
      kind: 'threat',
      subject: 'A word about $ctx.year',
      body: 'I remember what you did in ${ctx.persona.region}. I have the date, the room and the '
          'name of the person who was there. I am not asking for anything yet. I want you to know '
          'that I could.',
    );
  }

  void _threaten(SimContext ctx, Person person, Person? target) {
    if (target == null) return;
    target.mood = SimContext.clamp(target.mood - 12, 0, 100);
    target.bonds[person.id] = SimContext.clamp((target.bonds[person.id] ?? 0) - 22, -100, 100);
    if (target.opinion > 5 || person.opinion > 10) {
      _write(
        ctx,
        person,
        kind: 'warning',
        subject: '${target.name} is telling a story about you',
        body: '${target.name} spent an hour in ${_place(ctx, target)} telling anyone who would '
            'listen that you are the reason things went wrong in $ctx.year. I do not know if it '
            'is true. I know it is spreading.',
      );
    }
    ctx.note('$person.name threatened ${target.name} in a way that leaves no marks.',
        cause: 'fear: ${person.fearKind}');
  }

  void _leak(SimContext ctx, Person person, Person? target) {
    if (target == null) return;
          final secret = Secret(
        id: 'secret_leak_${ctx.tick}_${person.id}',
        subjectId: target.id,
        kind: 'leak',
        text: '$person.name gave a reporter in $ctx.year a folder about ${target.name}.',
        year: ctx.year,
        severity: 2,
        holderId: person.id,
        knownBy: [person.id, 'press'],
        carrierTrail: [
          SecretCarrier(personId: person.id, year: ctx.year, week: ctx.week),
          SecretCarrier(personId: 'press', year: ctx.year, week: ctx.week),
        ],
      );
    ctx.cast.addSecret(secret);
    person.secretIds.add(secret.id);
    ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + 5, 0, 100);
    ctx.emit(EventTypes.scandalExposed, data: {
      'title': 'The ${target.name} file',
      'severity': 8,
      'leak': true,
      'source': person.id,
    });
    ctx.note('$person.name gave a reporter a folder about ${target.name}.',
        cause: 'ambition: ${person.ambitionKind}');
  }

  void _help(SimContext ctx, Person person, Person? target) {
    if (target == null) return;
    person.bonds[target.id] = SimContext.clamp((person.bonds[target.id] ?? 0) + 16, -100, 100);
    target.bonds[person.id] = SimContext.clamp((target.bonds[person.id] ?? 0) + 18, -100, 100);
    target.mood = SimContext.clamp(target.mood + 10, 0, 100);
    if (target.id == 'player') {
      ctx.persona.influence += 1;
      _write(
        ctx,
        person,
        kind: 'request',
        subject: 'I covered for you',
        body: 'I told them you were with me in ${_place(ctx, person)} that night in $ctx.year. '
            'It was not true, but it was useful. I am not asking for anything. I am telling you '
            'so that you know what I am willing to do.',
      );
    }
  }

  void _reconcile(SimContext ctx, Person person, Person? target) {
    if (target == null) return;
    final before = person.bonds[target.id] ?? 0;
    if (before <= -35) return;
    person.bonds[target.id] = SimContext.clamp(before + 20, -100, 100);
    target.bonds[person.id] = SimContext.clamp((target.bonds[person.id] ?? 0) + 16, -100, 100);
    person.mood = SimContext.clamp(person.mood + 8, 0, 100);
    ctx.note('$person.name made peace with ${target.name}, or the beginning of it.',
        cause: 'a long argument');
  }

  void _gossip(SimContext ctx, Person person, Person? target) {
    if (target == null) return;
    final text = ctx.rng.chance(0.5)
        ? '$person.name told half of ${_place(ctx, person)} that ${target.name} is not as '
            'careful with money as people think.'
        : '$person.name said ${target.name} was seen leaving the same house in ${_place(ctx, target)} '
            'twice in one week in $ctx.year.';
    ctx.people.gossip.add(Gossip(
      year: ctx.year,
      week: ctx.week,
      text: text,
      carriers: [person.id, target.id],
    ));
    if (ctx.people.gossip.length > 40) {
      ctx.people.gossip.removeRange(0, ctx.people.gossip.length - 40);
    }
    target.mood = SimContext.clamp(target.mood - 4, 0, 100);
    ctx.emit(EventTypes.gossipSpread, data: {
      'text': text,
      'from': person.id,
      'to': target.id,
      'delta': -2,
    });
  }

  void _apply(SimContext ctx, Person person) {
    final age = person.age(ctx.year);
    if (age < 20) return;
    if (ctx.rng.chance(0.55)) {
      person.power = SimContext.clamp(person.power + ctx.rng.range(2, 6), 0, 100);
      person.mood = SimContext.clamp(person.mood + 8, 0, 100);
      if (ctx.rng.chance(0.2)) {
        _write(
          ctx,
          person,
          kind: 'text',
          subject: 'I got the job',
          body: 'They gave me the post in ${_place(ctx, person)}. I start on Monday. I know you '
              'did not ask, but you are the only person who knew I applied in $ctx.year.',
        );
      }
    } else {
      person.mood = SimContext.clamp(person.mood - 9, 0, 100);
      person.opinion = SimContext.clamp(person.opinion - 2, -100, 100);
    }
  }

  void _invest(SimContext ctx, Person person) {
    final success = ctx.rng.chance(0.45 + person.wealth / 300);
    if (success) {
      person.wealth = SimContext.clamp(person.wealth + ctx.rng.range(4, 11), 0, 100);
      person.mood = SimContext.clamp(person.mood + 4, 0, 100);
    } else {
      person.wealth = SimContext.clamp(person.wealth - ctx.rng.range(3, 9), 0, 100);
      person.mood = SimContext.clamp(person.mood - 7, 0, 100);
    }
  }

  void _move(SimContext ctx, Person person) {
    final city = ctx.city;
    if (city.districts.isEmpty) return;
    final target = ctx.rng.pick(city.districts);
    person.mood = SimContext.clamp(person.mood + (target.wealth > 50 ? 6 : -2), 0, 100);
    ctx.note('$person.name moved to ${target.name}.',
        cause: 'a change of address, and maybe more');
    if (person.opinion > 20) {
      _write(
        ctx,
        person,
        kind: 'letter',
        subject: 'A new address',
        body: 'I have moved to ${target.name}. The flat is smaller than the last one and the '
            'street is louder at night. Write to me there. $ctx.year.',
      );
    }
  }

  // --------------------------------------------------------------- messages

  void _messageTopUp(SimContext ctx) {
    if (ctx.cast.unreadCount >= 3) return;
    final living = ctx.people.living.where((p) => p.id != 'player').toList();
    if (living.isEmpty) return;
    final person = ctx.rng.pick(living);
    if (ctx.cast.inbox.any((m) => m.fromId == person.id && !m.read)) return;
    final place = _place(ctx, person);
    final district = ctx.city.byId(person.homeWardId) ?? ctx.city.districts.firstOrNull;
    final location = district?.name ?? place;

    if (person.opinion <= -35) {
      _writeThreat(ctx, person);
      return;
    }
    if (person.mood <= 32) {
      _write(
        ctx,
        person,
        kind: 'request',
        subject: 'I need a favour, and I hate asking',
        body: 'The rent in $location went up again and my hours were cut in $ctx.year. I need '
            '\$${500 + person.threat * 20} by Friday. I know what I am asking. I would not ask you '
            'if there was anyone else.',
      );
      return;
    }
    if (person.circle == 'press') {
      _write(
        ctx,
        person,
        kind: 'warning',
        subject: 'A question I have not printed',
        body: 'Two people in $location told me the same story about you and $ctx.year. I have '
            'not written it. I am giving you the chance to tell me why they are wrong. Not a '
            'statement. A conversation.',
      );
      return;
    }
    if (person.circle == 'crime') {
      _write(
        ctx,
        person,
        kind: 'invite',
        subject: 'Work, if you want it',
        body: 'There is a van arriving at the $location depot on Thursday. Nobody gets hurt. '
            'The driver is paid to look the other way. I need one more person who can keep their '
            'mouth shut. You were recommended by someone I trust.',
      );
      return;
    }
    if (person.circle == 'law') {
      _write(
        ctx,
        person,
        kind: 'note',
        subject: 'A file with your name in it',
        body: 'A case file crossed my desk in $location. Your name is on page four, not as a '
            'suspect. As a witness. I can lose it, or I can do my job. I would like to know which '
            'one you expect.',
      );
      return;
    }
    if (person.ambitionKind == 'love' || person.ambitionKind == 'family') {
      _write(
        ctx,
        person,
        kind: 'invite',
        subject: 'Sunday, if you are free',
        body: 'We are doing a late lunch in $location on Sunday. $person.name will burn '
            'something and I will pretend it is intentional. Come. Bring nothing. $ctx.year.',
      );
      return;
    }
    if (person.bonds.entries.any((e) => e.value <= -30)) {
      final enemyId = person.bonds.entries.firstWhere((e) => e.value <= -30).key;
      final enemy = ctx.people.byId(enemyId);
      _write(
        ctx,
        person,
        kind: 'warning',
        subject: 'Watch ${enemy?.name ?? 'your back'}',
        body: '${enemy?.name ?? 'Someone'} has been asking about your diary in $location. Not '
            'the published one. The other one. I do not know what they want. I know they were '
            'careful to ask people who owe them money.',
      );
      return;
    }
    _write(
      ctx,
      person,
      kind: ctx.rng.pick(const ['text', 'call', 'note']),
      subject: ctx.rng.pick(const [
        'A thing I remembered',
        'You were right about the meeting',
        'The story I told at dinner',
        'A name you should know',
      ]),
      body: ctx.rng.pick([
        'I saw $person.name in $location today. They asked after you, which surprised me, '
            'given $ctx.year. I said you were well. I did not say where you were.',
        'The thing about $location is that everyone knows everyone by the time they are thirty. '
            'That is useful if you are careful and fatal if you are not. $ctx.year.',
        'I remembered what you said in $ctx.year. It took me this long to understand it. You '
            'were not being kind. You were being accurate. There is a difference.',
        'There is a new person asking questions in $location. Young, polite, and not from here. '
            'I thought you should know before they find someone less careful than me.',
      ]),
    );
  }

  String _place(SimContext ctx, Person person) {
    final district = ctx.city.byId(person.homeWardId);
    if (district != null) return district.name;
    if (ctx.city.districts.isNotEmpty) return ctx.city.districts.first.name;
    return ctx.persona.region;
  }

  void _write(
    SimContext ctx,
    Person from, {
    required String kind,
    required String subject,
    required String body,
  }) {
    if (ctx.cast.unreadCount >= 8) return;
    ctx.cast.addMessage(CastMessage(
      id: 'msg_${ctx.tick}_${ctx.cast.lettersWritten}_${from.id}',
      fromId: from.id,
      year: ctx.year,
      week: ctx.week,
      kind: kind,
      subject: subject,
      body: body,
    ));
    ctx.emit(EventTypes.messageSent, data: {
      'from': from.id,
      'name': from.name,
      'subject': subject,
      'kind': kind,
    });
  }

  /// A secret travels through the cast one person at a time. Each new holder
  /// adds pressure; the press only needs one of them to talk.
  void _spreadSecrets(SimContext ctx) {
    for (final secret in List<Secret>.from(ctx.cast.secrets)) {
      if (secret.exposed) continue;
      secret.weeksAlive += 1;
      if (secret.knownBy.length < 12 && ctx.rng.chance(0.35)) {
        final carriers = secret.knownBy.where((id) => id != 'player' && id != 'press').toList();
        if (carriers.isNotEmpty) {
          final carrier = ctx.people.byId(carriers[ctx.rng.range(0, carriers.length - 1)]);
          if (carrier != null) {
            final bonds = carrier.bonds.entries
                .where((e) => e.value > 10 && !secret.knownBy.contains(e.key))
                .toList();
            if (bonds.isNotEmpty) {
              final next = bonds[ctx.rng.range(0, bonds.length - 1)].key;
              final listener = ctx.people.byId(next);
              if (listener != null) {
                secret.knownBy.add(listener.id);
                secret.carrierTrail.add(SecretCarrier(
                  personId: listener.id,
                  year: ctx.year,
                  week: ctx.week,
                ));
                listener.mood = SimContext.clamp(listener.mood - secret.severity, 0, 100);
                if (ctx.rng.chance(0.18)) {
                  ctx.note('${carrier.name} told ${listener.name} what they knew about '
                      '${secret.subjectId == 'player' ? 'you' : (ctx.people.byId(secret.subjectId)?.name ?? 'someone')}.',
                      cause: 'a story with legs');
                }
              }
            }
          }
        }
      }
      secret.pressure = SimContext.clamp(
        secret.pressure +
            secret.severity * 2 +
            (secret.knownBy.length > 3 ? 2 : 0) +
            (secret.kind == 'crime' || secret.kind == 'murder' ? 2 : 0),
        0,
        100,
      );
      final threshold = secret.subjectId == 'player' ? 26 : 58;
      if (secret.pressure >= threshold && ctx.rng.chance(secret.pressure / 220)) {
        secret.exposed = true;
        secret.carrierTrail.add(SecretCarrier(
          personId: 'press',
          year: ctx.year,
          week: ctx.week,
        ));
        final subject = secret.subjectId == 'player'
            ? 'you'
            : (ctx.people.byId(secret.subjectId)?.name ?? 'someone');
        ctx.media.scandalHeat = SimContext.clamp(
          ctx.media.scandalHeat + secret.severity * 2,
          0,
          100,
        );
        ctx.emit(EventTypes.scandalExposed, data: {
          'title': secret.text,
          'severity': secret.severity * 5,
          'leak': true,
          'spread': true,
        });
        ctx.note('The story about $subject reached the press. It travelled through '
            '${secret.knownBy.length} people first.', cause: 'a secret with a date');
      }
    }
  }

  void _buySilence(SimContext ctx, Map<String, Object?> args) {
    final secret = ctx.cast.secretById(args['secretId'] as String? ?? '');
    if (secret == null || secret.exposed) return;
    final cost = 800 + secret.severity * 900;
    if (ctx.persona.cash < cost) {
      ctx.note('Silence costs \$$cost. You do not have it.');
      return;
    }
    ctx.persona.cash -= cost;
    secret.pressure = SimContext.clamp(secret.pressure - 24, 0, 100);
    if (secret.knownBy.length > 2) {
      final removable = secret.knownBy.lastWhere((id) => id != 'player' && id != 'press',
          orElse: () => 'player');
      if (removable != 'player') {
        secret.knownBy.remove(removable);
        final person = ctx.people.byId(removable);
        if (person != null) {
          person.opinion = SimContext.clamp(person.opinion + 6, -100, 100);
          person.remember(MemoryEntry(
            year: ctx.year,
            week: ctx.week,
            text: 'You paid for their silence in ${ctx.year}. It was not an insult.',
            delta: 6,
            kind: 'money',
          ));
        }
      }
    }
    ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 1, 0, 100);
    ctx.note('You bought silence for \$$cost. One fewer person knows.', cause: 'a price for quiet');
  }

  void _confessSecret(SimContext ctx, Map<String, Object?> args) {
    final secret = ctx.cast.secretById(args['secretId'] as String? ?? '');
    if (secret == null || secret.exposed) return;
    secret
      ..exposed = true
      ..pressure = 0;
    ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 4, 0, 100);
    ctx.persona.integrity = SimContext.clamp(ctx.persona.integrity + 4, 0, 100);
    ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat - 8, 0, 100);
    ctx.emit(EventTypes.scandalExposed, data: {
      'title': secret.text,
      'severity': secret.severity * 2,
      'confession': true,
    });
    ctx.note('You told the story first, in your own words. It cost less than being caught.',
        cause: 'the truth, early');
  }

  void _attackSource(SimContext ctx, Map<String, Object?> args) {
    final secret = ctx.cast.secretById(args['secretId'] as String? ?? '');
    if (secret == null || secret.exposed) return;
    final holder = ctx.people.byId(secret.holderId);
    if (holder == null) return;
    if (ctx.persona.cash < 500) {
      ctx.note('A source needs money and a reason. You have neither.');
      return;
    }
    ctx.persona.cash -= 500;
    secret.pressure = SimContext.clamp(secret.pressure - 12, 0, 100);
    holder
      ..opinion = SimContext.clamp(holder.opinion - 28, -100, 100)
      ..threat = SimContext.clamp(holder.threat + 10, 0, 100);
    holder.remember(MemoryEntry(
      year: ctx.year,
      week: ctx.week,
      text: 'You came for them over what they knew in ${ctx.year}.',
      delta: -28,
      kind: 'threat',
    ));
    ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 3, 0, 100);
    ctx.note('You went after ${holder.name}. The story slowed. The person did not forget.',
        cause: 'a source, warned');
  }

  // ------------------------------------------------------------ dirt & hooks

  void _yearlyDirt(SimContext ctx) {
    // People who hold leverage sometimes use it when the player is exposed.
    for (final lever in ctx.cast.liveLeverage) {
      if (lever.targetId != 'player') continue;
      if (ctx.rng.chance(0.04 + lever.power / 900)) {
        lever.used = true;
        final holder = ctx.people.byId(lever.holderId);
        ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + 8, 0, 100);
        ctx.emit(EventTypes.scandalExposed, data: {
          'title': holder == null ? 'An old file' : 'The ${holder.name} file',
          'severity': lever.power ~/ 3,
          'leak': true,
        });
        ctx.note('${holder?.name ?? 'Someone'} used what they knew. The story broke in the same week.',
            cause: 'a hook called in');
      }
    }
  }

  void _createPlayerSecret(SimContext ctx, String kind, String text, int severity) {
    final exists = ctx.cast.secrets.any((s) =>
        s.subjectId == 'player' && s.kind == kind && s.year == ctx.year);
    if (exists) return;
    final holder = ctx.people.living.isEmpty ? null : ctx.rng.pick(ctx.people.living);
    final secret = Secret(
      id: 'secret_player_${ctx.tick}_$kind',
      subjectId: 'player',
      kind: kind,
      text: text,
      year: ctx.year,
      severity: severity,
      holderId: holder?.id ?? 'press',
      knownBy: [if (holder != null) holder.id, 'press'],
      carrierTrail: [
        if (holder != null)
          SecretCarrier(personId: holder.id, year: ctx.year, week: ctx.week),
        SecretCarrier(personId: 'press', year: ctx.year, week: ctx.week),
      ],
    );
    ctx.cast.addSecret(secret);
    if (holder != null) {
      holder.secretIds.add(secret.id);
      ctx.cast.leverage.add(Leverage(
        id: 'lever_${secret.id}',
        holderId: holder.id,
        targetId: 'player',
        secretId: secret.id,
        power: severity * 18,
        year: ctx.year,
      ));
    }
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    switch (event.type) {
      case EventTypes.bribeAccepted:
        _createPlayerSecret(
          ctx,
          'bribe',
          'In $ctx.year you took an envelope in a car park and someone kept the receipt.',
          3,
        );
      case EventTypes.crimeCommitted:
        _createPlayerSecret(
          ctx,
          'crime',
          'In $ctx.year you were part of a job that the police still call open.',
          event.n('severity').toInt().clamp(2, 5),
        );
      case EventTypes.plotExposed:
        _createPlayerSecret(
          ctx,
          'violence',
          'In $ctx.year a plan you were part of went wrong, and the file still has your name in it.',
          4,
        );
      case EventTypes.electionWon:
        for (final p in ctx.people.living.where((p) => p.partyId == ctx.parties.playerPartyId)) {
          p.mood = SimContext.clamp(p.mood + 6, 0, 100);
        }
      case EventTypes.electionLost:
        for (final p in ctx.people.living.where((p) => p.partyId == ctx.parties.playerPartyId)) {
          p.mood = SimContext.clamp(p.mood - 8, 0, 100);
        }
      case EventTypes.imprisoned:
        for (final p in ctx.people.living) {
          if (p.opinion < 0) continue;
          p.opinion = SimContext.clamp(p.opinion - 8, -100, 100);
          p.remember(MemoryEntry(
            year: ctx.year,
            week: ctx.week,
            text: 'He heard you were sent away in $ctx.year.',
            delta: -8,
            kind: 'prison',
          ));
        }
      default:
        break;
    }
  }

  // --------------------------------------------------------------- actions

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'messageRead':
        final id = args['messageId'] as String?;
        for (final m in ctx.cast.messages) {
          if (m.id == id) m.read = true;
        }
        return true;
      case 'messageReply':
        _reply(ctx, args);
        return true;
      case 'blackmailSecret':
        _blackmail(ctx, args);
        return true;
      case 'exposeSecret':
        _expose(ctx, args);
        return true;
      case 'buySilence':
        _buySilence(ctx, args);
        return true;
      case 'confessSecret':
        _confessSecret(ctx, args);
        return true;
      case 'attackSource':
        _attackSource(ctx, args);
        return true;
      default:
        return false;
    }
  }

  void _reply(SimContext ctx, Map<String, Object?> args) {
    final id = args['messageId'] as String?;
    final reply = args['reply'] as String? ?? 'meet';
    CastMessage? message;
    for (final m in ctx.cast.messages) {
      if (m.id == id) message = m;
    }
    if (message == null || message.replied) return;
    final person = ctx.people.byId(message.fromId);
    message
      ..read = true
      ..replied = true;
    if (person == null || !person.alive) return;

    switch (reply) {
      case 'help':
        final cost = (500 + person.threat * 20).clamp(500, 5000);
        if (ctx.persona.cash < cost) {
          ctx.note('You could not cover $person.name. The message sat unanswered.');
          return;
        }
        ctx.persona.cash -= cost;
        person
          ..opinion = SimContext.clamp(person.opinion + 14, -100, 100)
          ..mood = SimContext.clamp(person.mood + 16, 0, 100);
        person.bonds['player'] = SimContext.clamp((person.bonds['player'] ?? 0) + 20, -100, 100);
        person.remember(MemoryEntry(
          year: ctx.year,
          week: ctx.week,
          text: 'You paid when nobody else would. $ctx.year.',
          delta: 14,
          kind: 'favour',
        ));
        ctx.note('You sent $person.name \$$cost.', cause: 'a message that mattered');
      case 'refuse':
        person
          ..opinion = SimContext.clamp(person.opinion - 10, -100, 100)
          ..threat = SimContext.clamp(person.threat + 4, 0, 100);
        person.remember(MemoryEntry(
          year: ctx.year,
          week: ctx.week,
          text: 'You said no when he asked in $ctx.year.',
          delta: -10,
          kind: 'refusal',
        ));
        ctx.note('You turned $person.name down.', cause: 'the cost was too high');
      case 'warn':
        person
          ..mood = SimContext.clamp(person.mood + 4, 0, 100)
          ..threat = SimContext.clamp(person.threat + 2, 0, 100);
        ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 1, 0, 100);
        ctx.note('You warned $person.name that someone was asking questions.',
            cause: 'a favour in advance');
      default:
        person
          ..opinion = SimContext.clamp(person.opinion + 5, -100, 100)
          ..mood = SimContext.clamp(person.mood + 5, 0, 100);
        person.bonds['player'] = SimContext.clamp((person.bonds['player'] ?? 0) + 8, -100, 100);
        ctx.note('You met $person.name in person. It cost an afternoon and bought a little trust.');
    }
    ctx.cast.addMessage(CastMessage(
      id: 'msg_reply_${ctx.tick}_${message.id}',
      fromId: person.id,
      year: ctx.year,
      week: ctx.week,
      kind: 'text',
      subject: 'Re: ${message.subject}',
      body: switch (reply) {
        'help' => 'I will not forget this. I mean it. $ctx.year.',
        'refuse' => 'Understood. I should not have asked. I will remember that I did.',
        'warn' => 'So it is true. Thank you. I will be careful who I open the door to.',
        _ => 'Good. I will be at the place in ${_place(ctx, person)} at six. Do not bring anyone.',
      },
      read: true,
    ));
  }

  void _blackmail(SimContext ctx, Map<String, Object?> args) {
    final secret = ctx.cast.secretById(args['secretId'] as String? ?? '');
    if (secret == null || secret.exposed) return;
    if (!secret.knownBy.contains('player')) {
      ctx.note('You do not know enough to use that.');
      return;
    }
    final subject = ctx.people.byId(secret.subjectId);
    if (subject == null || !subject.alive) return;
    final haul = 900 + secret.severity * 700;
    ctx.persona.cash += haul;
    ctx.persona.influence += 1;
    subject
      ..opinion = SimContext.clamp(subject.opinion - 32, -100, 100)
      ..threat = SimContext.clamp(subject.threat + 12, 0, 100);
    subject.remember(MemoryEntry(
      year: ctx.year,
      week: ctx.week,
      text: 'You put a price on what you knew in $ctx.year.',
      delta: -32,
      kind: 'blackmail',
    ));
    secret.exposed = true;
    ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 5, 0, 100);
    ctx.emit(EventTypes.blackmailUsed, data: {
      'personId': subject.id,
      'amount': haul,
    });
    ctx.note('You used the file on ${subject.name} and collected \$$haul.',
        cause: 'the thing you knew');
    if (ctx.rng.chance(0.35)) {
      ctx.emit(EventTypes.scandalExposed, data: {
        'title': 'The ${subject.name} file',
        'severity': 8,
        'leak': true,
      });
    }
  }

  void _expose(SimContext ctx, Map<String, Object?> args) {
    final secret = ctx.cast.secretById(args['secretId'] as String? ?? '');
    if (secret == null || secret.exposed) return;
    if (!secret.knownBy.contains('player')) return;
    secret.exposed = true;
    ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + 8, 0, 100);
    ctx.emit(EventTypes.scandalExposed, data: {
      'title': secret.text,
      'severity': secret.severity * 5,
      'leak': true,
    });
    final subject = ctx.people.byId(secret.subjectId);
    if (subject != null) {
      subject
        ..opinion = SimContext.clamp(subject.opinion - 45, -100, 100)
        ..threat = SimContext.clamp(subject.threat + 15, 0, 100);
    }
    ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 3, 0, 100);
    ctx.note('You put the file on ${subject?.name ?? 'someone'} into the open.',
        cause: 'a choice that cannot be undone');
  }
}

class _Candidate {
  final String verb;
  final String? targetId;
  final int score;
  final int weeks;

  const _Candidate({
    required this.verb,
    required this.targetId,
    required this.score,
    required this.weeks,
  });
}
