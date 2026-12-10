import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../cast/cast_state.dart';
import '../crime/crime_state.dart';
import '../people/people_state.dart';
import 'syndicate_state.dart';

/// A criminal organisation built on living people.
///
/// You get in through a job, a prison contact or a favour. Once inside, the
/// ladder is real: runners, soldiers, lieutenants and a boss who watches you.
/// Territory pays, police pressure grows, and someone always wants your place.
class SyndicateModule extends SimModule {
  @override
  String get id => 'syndicate';

  @override
  int get order => 34;

  @override
  Set<String> get interests => {
        EventTypes.crimeCommitted,
        EventTypes.imprisoned,
        EventTypes.releasedFromPrison,
        EventTypes.crimeTrial,
        EventTypes.plotLanded,
      };

  @override
  void onTick(SimContext ctx) {
    final group = ctx.syndicate;
    if (!group.joined) return;
    group.weeksActive += 1;
    group.income = group.territory.length * 650 + group.rank * 350;
    ctx.persona.cash += group.income ~/ 2;
    group.policePressure = SimContext.clamp(
      group.policePressure +
          ctx.crime.heat ~/ 35 +
          (group.atWar ? 2 : 0) -
          (group.rank >= 4 ? 2 : 0) +
          ctx.rng.range(-2, 2),
      0,
      100,
    );

    if (ctx.week % 4 == 0) {
      _loyalty(ctx, group);
    }
    if (!group.joined && group.reportFiled && group.policeAid < 3 && ctx.rng.chance(0.06)) {
      _policeRetaliation(ctx, group);
    }
    if (group.atWar && ctx.week % 3 == 0) {
      _skirmish(ctx, group);
    }
    if (group.policePressure >= 82 && ctx.rng.chance(0.22)) {
      _raid(ctx, group);
    }
  }

  void _loyalty(SimContext ctx, SyndicateState group) {
    for (final member in group.living) {
      final person = ctx.people.byId(member.personId);
      if (person == null || !person.alive) {
        member.alive = false;
        continue;
      }
      final drift = (person.opinion ~/ 18) + (group.rank >= 3 ? 2 : -1) - member.ambition ~/ 22;
      member.loyalty = SimContext.clamp(member.loyalty + drift + ctx.rng.range(-2, 2), 0, 100);
      if (member.loyalty < 28 && member.ambition > 55 && ctx.rng.chance(0.16)) {
        _betray(ctx, group, member, person);
      }
    }
  }

  void _betray(SimContext ctx, SyndicateState group, SyndicateMember member, Person person) {
    member.alive = false;
    group.history.add('${ctx.year}: ${person.name} left with the Tuesday money.');
    ctx.persona.cash = (ctx.persona.cash - (400 + member.debt)).clamp(0, 999999999);
    person
      ..opinion = SimContext.clamp(person.opinion - 45, -100, 100)
      ..threat = SimContext.clamp(person.threat + 10, 0, 100);
    person.remember(MemoryEntry(
      year: ctx.year,
      week: ctx.week,
      text: 'You let them down in the ${group.name}, and they took what was owed.',
      delta: -45,
      kind: 'betrayal',
    ));
    ctx.emit(EventTypes.castFellOut, data: {
      'a': person.id,
      'b': 'player',
      'reason': 'a betrayal inside ${group.name}',
    });
    ctx.note('${person.name} left the ${group.name} with the money and a story.',
        cause: 'a ladder with too many hands');
  }

  void _skirmish(SimContext ctx, SyndicateState group) {
    final win = ctx.rng.chance(0.45 + group.loyaltyAverage / 300 + group.rank * 0.04);
    if (win) {
      group.history.add('${ctx.year}: a street won against ${group.warWith ?? 'a rival crew'}.');
      group.policePressure = SimContext.clamp(group.policePressure + 3, 0, 100);
      ctx.note('A skirmish went your way. The street is quieter and the police are not.',
          cause: 'a war you did not start');
    } else {
      group.history.add('${ctx.year}: a street lost. Two people did not come back.');
      group.policePressure = SimContext.clamp(group.policePressure + 6, 0, 100);
      if (group.territory.length > 1) group.territory.removeLast();
      final member = group.living.isEmpty ? null : ctx.rng.pick(group.living);
      if (member != null) {
        member.alive = false;
        final person = ctx.people.byId(member.personId);
        if (person != null) person.alive = false;
      }
      ctx.note('You lost a street and a person. The war is now a debt.',
          cause: 'a rival with better information');
    }
    if (ctx.rng.chance(0.2)) {
      group.atWar = false;
      group.warWith = null;
      ctx.note('A truce was agreed in a car park. Nobody shook hands.', cause: 'a war that ran out of money');
    }
  }

  void _raid(SimContext ctx, SyndicateState group) {
    group.policePressure = SimContext.clamp(group.policePressure - 30, 0, 100);
    final detectives = ctx.people.living.where((p) => p.circle == 'law').toList();
    final detective = detectives.isEmpty ? null : ctx.rng.pick(detectives);
    ctx.crime.caseFile = CrimeCase(
      id: 'syndicate_case_${ctx.tick}',
      title: 'the ${group.name}',
      detectiveId: detective?.id ?? '',
      evidence: 48 + group.rank * 6,
    );
    ctx.emit(EventTypes.crimeArrested, data: {'title': 'the ${group.name}'});
    ctx.note('The police raided the ${group.name}. They had a list and your name was near the top.',
        cause: 'pressure that had to go somewhere');
  }

  void _policeRetaliation(SimContext ctx, SyndicateState group) {
    final boss = ctx.people.byId(group.bossId);
    if (boss == null || !boss.alive) return;
    if (ctx.rng.chance(0.5)) {
      ctx.persona.cash = (ctx.persona.cash - 700).clamp(0, 999999999);
      ctx.note('${boss.name} sent someone to your door. The repair bill was \$700.',
          cause: 'a statement with your name on it');
    } else {
      ctx.persona.health = SimContext.clamp(ctx.persona.health - 4, 0, 100);
      ctx.state.life.health = SimContext.clamp(ctx.state.life.health - 4, 0, 100);
      ctx.note('Two men from the ${group.name} caught you on Pellham Street. You were lucky.',
          cause: 'a statement with your name on it');
    }
    boss.threat = SimContext.clamp(boss.threat + 6, 0, 100);
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'joinSyndicate':
        return _join(ctx);
      case 'reportCrew':
        return _reportCrew(ctx);
      case 'aidDetective':
        return _aidDetective(ctx);
      case 'claimReward':
        return _claimReward(ctx);
      case 'takeTerritory':
        return _takeTerritory(ctx, args);
      case 'challengeBoss':
        return _challenge(ctx);
      case 'helpPolice':
        return _helpPolice(ctx);
      case 'makePeace':
        return _peace(ctx);
      default:
        return false;
    }
  }

  bool _reportCrew(SimContext ctx) {
    final group = ctx.syndicate;
    if (group.policeAid >= 3) {
      ctx.note('The file is already closed. Collect the reward.');
      return true;
    }
    if (group.reportFiled) {
      ctx.note('You already gave a statement. Work with the detective first.');
      return true;
    }
    final pool = ctx.people.living
        .where((p) => p.circle == 'crime' && p.threat > 25)
        .toList()
      ..sort((a, b) => b.threat.compareTo(a.threat));
    if (pool.isEmpty) {
      ctx.note('You have no crew to report. The street is quiet.');
      return true;
    }
    final boss = pool.first;
    group
      ..bossId = boss.id
      ..reportFiled = true
      ..policeAid = 1
      ..policePressure = SimContext.clamp(group.policePressure + 12, 0, 100);
    group.history.add('${ctx.year}: reported the ${group.name} to the police.');
    final detectives = ctx.people.living.where((p) => p.circle == 'law').toList();
    final detective = detectives.isEmpty ? null : ctx.rng.pick(detectives);
    if (detective != null) {
      detective.opinion = SimContext.clamp(detective.opinion + 18, -100, 100);
      ctx.cast.addMessage(CastMessage(
        id: 'msg_police_${ctx.tick}',
        fromId: detective.id,
        year: ctx.year,
        week: ctx.week,
        kind: 'note',
        subject: 'Your statement',
        body: 'We have your statement about the ${group.name}. It is not enough on its own. '
            'Come back and help us build the file. Do not talk to that street. '
            'Detective ${detective.name}, ${ctx.year}.',
      ));
    }
    // Do not overwrite a case the player is already fighting.
    ctx.crime.caseFile ??= CrimeCase(
      id: 'police_case_${ctx.tick}',
      title: 'the ${group.name}',
      detectiveId: detective?.id ?? '',
      evidence: 28,
    );
    boss
      ..opinion = SimContext.clamp(boss.opinion - 60, -100, 100)
      ..threat = SimContext.clamp(boss.threat + 12, 0, 100);
    boss.remember(MemoryEntry(
      year: ctx.year,
      week: ctx.week,
      text: 'You went to the police about the ${group.name} in ${ctx.year}.',
      delta: -60,
      kind: 'betrayal',
    ));
    if (boss.threat > 45 && ctx.rng.chance(0.35)) {
      ctx.persona.health = SimContext.clamp(ctx.persona.health - 4, 0, 100);
      ctx.state.life.health = SimContext.clamp(ctx.state.life.health - 4, 0, 100);
      ctx.note('${boss.name} heard about the statement before the week ended. Your ribs remember.',
          cause: 'a report that travelled faster than the police');
    }
    ctx.note('You reported the ${group.name}. The police have a file and the street has a rumour.',
        cause: 'a citizen who chose a side');
    return true;
  }

  bool _aidDetective(SimContext ctx) {
    final group = ctx.syndicate;
    if (!group.reportFiled || group.policeAid >= 3) {
      ctx.note('There is no open file for you to help with.');
      return true;
    }
    if (ctx.persona.influence < 2) {
      ctx.note('Working the file takes two influence and a free afternoon.');
      return true;
    }
    ctx.persona.influence -= 2;
    final chance = 0.5 + ctx.persona.skill('street') / 250;
    if (ctx.rng.chance(chance)) {
      group.policeAid += 1;
      ctx.crime.caseFile?.evidence =
          SimContext.clamp((ctx.crime.caseFile?.evidence ?? 30) + 18, 0, 100);
      ctx.note('You gave the detective a name and a date. The file is stronger.',
          cause: 'a witness who kept the receipts');
      if (group.policeAid >= 3) {
        group.rewardReady = true;
        group.history.add('${ctx.year}: the ${group.name} was taken apart by the police.');
        final boss = ctx.people.byId(group.bossId);
        if (boss != null) {
          boss.alive = false;
          ctx.crime.caseFile?.resolved = true;
          ctx.crime.caseFile?.outcome = 'The crew was broken by a witness.';
        }
        ctx.unlock('police_witness', 'Brought down a crew from the outside');
        ctx.note('The ${group.name} was taken apart. The detective says there is a reward.',
            cause: 'three statements and a date');
      }
    } else {
      final boss = ctx.people.byId(group.bossId);
      if (boss != null) boss.threat = SimContext.clamp(boss.threat + 8, 0, 100);
      ctx.persona.health = SimContext.clamp(ctx.persona.health - 3, 0, 100);
      ctx.state.life.health = SimContext.clamp(ctx.state.life.health - 3, 0, 100);
      ctx.note('The meeting was watched. You lost blood and the file did not move.',
          cause: 'a detective who was followed');
    }
    return true;
  }

  bool _claimReward(SimContext ctx) {
    final group = ctx.syndicate;
    if (!group.rewardReady || group.rewardPaid) {
      ctx.note('There is no reward waiting.');
      return true;
    }
    group
      ..rewardReady = false
      ..rewardPaid = true;
    ctx.persona.cash += 7500;
    ctx.persona.approval = SimContext.clamp(ctx.persona.approval + 2, 0, 100);
    group.history.add('${ctx.year}: collected the witness reward.');
    ctx.note('You collected \$7,500 and a receipt with your name on it.',
        cause: 'the price of a statement');
    return true;
  }

  bool _join(SimContext ctx) {
    final group = ctx.syndicate;
    if (group.joined) return true;
    if (group.reportFiled) {
      ctx.note('You already gave a statement. The ${group.name} will not take you now.');
      return true;
    }
    final eligible = ctx.crime.jobsDone > 0 ||
        ctx.persona.inPrison ||
        ctx.crime.caseFile != null ||
        ctx.persona.criminalRecord > 10;
    if (!eligible) {
      ctx.note('Nobody in the ${group.name} knows your name yet. Do a job first.');
      return true;
    }
    final pool = ctx.people.living
        .where((p) => p.circle == 'crime' || p.circle == 'street')
        .toList()
      ..sort((a, b) => b.threat.compareTo(a.threat));
    if (pool.isEmpty) return true;
    final boss = pool.first;
    group
      ..joined = true
      ..bossId = boss.id
      ..rank = 1
      ..policePressure = 18
      ..territory = [boss.homeWardId ?? 'docks'];
    for (final person in pool.take(5)) {
      if (person.id == boss.id) continue;
      group.members.add(SyndicateMember(
        personId: person.id,
        role: 'runner',
        loyalty: 45 + person.opinion ~/ 5,
        ambition: person.threat ~/ 2,
        debt: ctx.rng.range(0, 1200),
      ));
    }
    group.members.add(SyndicateMember(
      personId: boss.id,
      role: 'boss',
      loyalty: 30,
      ambition: 85,
      debt: 0,
    ));
    group.history.add('${ctx.year}: joined the ${group.name} as a runner.');
    ctx.emit(EventTypes.arcStarted, data: {'kind': 'syndicate', 'title': group.name});
    ctx.note('You are in the ${group.name}. ${boss.name} gave you a name and a debt.',
        cause: 'a door that opened from the inside');
    ctx.cast.addMessage(CastMessage(
      id: 'msg_syndicate_${ctx.tick}',
      fromId: boss.id,
      year: ctx.year,
      week: ctx.week,
      kind: 'note',
      subject: 'The rules',
      body: 'You work for me now. You do not touch the docks without asking. You do not talk '
          'to the police. You do not get rich before I do. ${boss.name}, ${ctx.year}.',
    ));
    return true;
  }

  bool _takeTerritory(SimContext ctx, Map<String, Object?> args) {
    final group = ctx.syndicate;
    if (!group.joined) return true;
    final districtId = args['districtId'] as String?;
    final district = ctx.city.byId(districtId);
    if (district == null || group.territory.contains(district.id)) return true;
    final cost = 1200 + group.territory.length * 800;
    if (ctx.persona.cash < cost) {
      ctx.note('A move on ${district.name} costs \$$cost.');
      return true;
    }
    ctx.persona.cash -= cost;
    final chance = 0.35 + group.rank * 0.12 + group.loyaltyAverage / 300 - district.policePresence / 300;
    if (ctx.rng.chance(chance)) {
      group.territory.add(district.id);
      group.history.add('${ctx.year}: took a corner of ${district.name}.');
      ctx.note('You took a corner of ${district.name}. The shopkeepers paid and remembered your face.',
          cause: 'money and a crew');
    } else {
      group.atWar = true;
      group.warWith = district.gangNames.isEmpty ? 'a rival crew' : district.gangNames.first;
      group.policePressure = SimContext.clamp(group.policePressure + 10, 0, 100);
      group.history.add('${ctx.year}: a move on ${district.name} went wrong.');
      ctx.note('The move on ${district.name} failed. You are at war with ${group.warWith}.',
          cause: 'a corner that was already held');
    }
    return true;
  }

  bool _challenge(SimContext ctx) {
    final group = ctx.syndicate;
    if (!group.joined || group.rank >= 4) return true;
    if (ctx.persona.influence < 3) {
      ctx.note('A challenge needs three influence and a room that will listen.');
      return true;
    }
    ctx.persona.influence -= 3;
    final boss = group.members.where((m) => m.role == 'boss').firstOrNull;
    final bossPower = boss == null ? 40 : boss.loyalty + boss.ambition;
    final playerPower = group.living.fold<int>(0, (sum, m) => sum + m.loyalty) ~/ 2;
    if (playerPower > bossPower) {
      if (boss != null) boss.alive = false;
      group
        ..rank = 4
        ..bossId = 'player';
      for (final member in group.living) {
        member.loyalty = SimContext.clamp(member.loyalty - 10, 0, 100);
      }
      group.history.add('${ctx.year}: took the ${group.name}.');
      ctx.note('You took the ${group.name}. The room was quiet and nobody argued.',
          cause: 'a ladder climbed in one night');
      ctx.unlock('syndicate_boss', 'Took over a criminal organisation');
    } else {
      group.policePressure = SimContext.clamp(group.policePressure + 15, 0, 100);
      group.history.add('${ctx.year}: a challenge failed. The boss knows.');
      final hostile = ctx.people.byId(group.bossId);
      if (hostile != null) {
        hostile
          ..opinion = SimContext.clamp(hostile.opinion - 40, -100, 100)
          ..threat = SimContext.clamp(hostile.threat + 15, 0, 100);
      }
      ctx.note('The challenge failed. ${hostile?.name ?? 'The boss'} knows your name now.',
          cause: 'a room that chose the other person');
    }
    return true;
  }

  bool _helpPolice(SimContext ctx) {
    final group = ctx.syndicate;
    if (!group.joined) return true;
    group
      ..joined = false
      ..rank = 0
      ..atWar = false
      ..warWith = null
      ..policePressure = 0;
    group.history.add('${ctx.year}: gave evidence to the police.');
    ctx.persona.criminalRecord = SimContext.clamp(ctx.persona.criminalRecord - 10, 0, 100);
    ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + 5, 0, 100);
    final detectives = ctx.people.living.where((p) => p.circle == 'law').toList();
    if (detectives.isNotEmpty) {
      final detective = detectives.first;
      detective.opinion = SimContext.clamp(detective.opinion + 20, -100, 100);
      ctx.cast.addMessage(CastMessage(
        id: 'msg_witness_${ctx.tick}',
        fromId: detective.id,
        year: ctx.year,
        week: ctx.week,
        kind: 'note',
        subject: 'Your statement',
        body: 'You gave us the ${group.name}. The file is open and your name is protected for now. '
            'Do not talk to anyone from that street. Detective ${detective.name}, ${ctx.year}.',
      ));
    }
    for (final member in group.members) {
      if (!member.alive) continue;
      final person = ctx.people.byId(member.personId);
      if (person == null) continue;
      person.opinion = SimContext.clamp(person.opinion - 55, -100, 100);
      person.remember(MemoryEntry(
        year: ctx.year,
        week: ctx.week,
        text: 'You gave the ${group.name} to the police in ${ctx.year}.',
        delta: -55,
        kind: 'betrayal',
      ));
    }
    ctx.emit(EventTypes.plotExposed, data: {'plotter': group.bossId, 'kind': 'syndicate'});
    ctx.note('You gave the ${group.name} to the police. The street will remember.',
        cause: 'a witness, not a soldier');
    return true;
  }

  bool _peace(SimContext ctx) {
    final group = ctx.syndicate;
    if (!group.joined || !group.atWar) return true;
    final cost = 3000;
    if (ctx.persona.cash < cost) {
      ctx.note('A truce costs \$$cost and you do not have it.');
      return true;
    }
    ctx.persona.cash -= cost;
    group
      ..atWar = false
      ..warWith = null
      ..policePressure = SimContext.clamp(group.policePressure - 8, 0, 100);
    ctx.note('You bought a truce. It will hold until someone finds a better price.',
        cause: 'money instead of blood');
    return true;
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final group = ctx.syndicate;
    if (event.type == EventTypes.crimeCommitted && !group.joined) {
      if (event.n('take') > 1500 && ctx.rng.chance(0.35)) {
        group.history.add('${ctx.year}: a job noticed by the ${group.name}.');
        ctx.note('Someone from the ${group.name} watched how you handled the job.',
            cause: 'work that gets noticed');
      }
    }
    if (event.type == EventTypes.imprisoned && !group.joined) {
      ctx.note('A man in the exercise yard says the ${group.name} has work for someone careful.',
          cause: 'a prison contact');
    }
    if (event.type == EventTypes.releasedFromPrison) {
      group.policePressure = SimContext.clamp(group.policePressure + 12, 0, 100);
    }
  }
}
