import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import '../../data/life/life_event.dart';
import '../../data/life/life_events.dart';
import '../persona/persona_state.dart';
import 'life_state.dart';

/// The life sim. One year passes at a time: the body ages, money moves, family
/// changes and one authored event from the catalogue asks a real question.
///
/// Politics is gated behind [LifeState.politicsStarted], so a life can be lived
/// without ever entering it.
class LifeModule extends SimModule {
  @override
  String get id => 'life';

  @override
  int get order => 12;

  @override
  Set<String> get interests => {
        EventTypes.death,
        EventTypes.lifeMarriage,
        EventTypes.lifePartner,
        EventTypes.lifeChild,
        EventTypes.lifeJob,
        EventTypes.lifeHome,
        EventTypes.lifeCar,
        EventTypes.lifeDivorce,
        EventTypes.lifeAffair,
        EventTypes.lifeEducation,
        EventTypes.lifeFriend,
        EventTypes.lifeHobby,
        EventTypes.lifeCrime,
        EventTypes.lifePrison,
        EventTypes.lifeIllness,
        EventTypes.lifeMove,
        EventTypes.lifePolitics,
        EventTypes.lifeRetire,
        EventTypes.lifeDebt,
      };

  static const _firstNames = [
    'Ada', 'Branko', 'Cora', 'Dario', 'Elin', 'Felix', 'Greta', 'Hana', 'Ines', 'Jonas',
    'Katja', 'Lior', 'Marek', 'Nina', 'Otto', 'Petra', 'Quinn', 'Rafe', 'Sofia', 'Tove',
  ];

  static const _lastNames = [
    'Aksoy', 'Bauer', 'Costa', 'Dumas', 'Eriksen', 'Farkas', 'Gallo', 'Haas', 'Ivanova',
    'Jansen', 'Kovac', 'Laine', 'Moreau', 'Novak', 'Ostrowski', 'Pahl', 'Rosen', 'Sato',
  ];

  @override
  void onTick(SimContext ctx) {
    final life = ctx.state.life;
    if (!life.alive) return;
    if (life.lastEventYear == ctx.year) return;

    final age = life.age(ctx.year);
    _prison(ctx, life);
    _ageBody(ctx, life, age);
    if (!life.alive) return;
    _money(ctx, life, age);
    _family(ctx, life, age);
    _milestones(ctx, life, age);
    _offerEvent(ctx, life, age);
    life.lastEventYear = ctx.year;
  }

  void _ageBody(SimContext ctx, LifeState life, int age) {
    var health = 0;
    if (age > 30) health -= (age - 30) ~/ 12;
    if (age > 60) health -= 1;
    if (age > 75) health -= 1;
    if (life.flags.contains('smoker')) health -= 1;
    if (life.flags.contains('heavy drinker')) health -= 1;
    if (age < 20) health += 1;
    life.health = SimContext.clamp(life.health + health, 0, 100);

    if (age < 22 && life.education != 'none') {
      life.smarts = SimContext.clamp(life.smarts + 1, 0, 100);
    }
    if (age > 35) {
      life.looks = SimContext.clamp(life.looks - (age > 55 ? 1 : 0), 0, 100);
    }
    final happyTarget = 50 +
        (life.married ? 6 : 0) +
        (life.children.isNotEmpty ? 4 : 0) +
        (life.health > 60 ? 5 : -5) +
        (life.debt > 20000 ? -8 : 0);
    life.happiness = SimContext.clamp(
      life.happiness + (life.happiness < happyTarget ? 1 : -1),
      0,
      100,
    );
    life.reputation = SimContext.clamp(
      life.reputation + (life.reputation < 50 ? 1 : (life.reputation > 50 ? -1 : 0)),
      0,
      100,
    );

    final base = age < 40
        ? 0.0006
        : age < 60
            ? 0.004
            : age < 75
                ? 0.02
                : age < 85
                    ? 0.06
                    : age < 95
                        ? 0.15
                        : 0.35;
    final risk = base * (1 + (100 - life.health) / 45);
    if (life.health <= 0 || age >= 108 || ctx.rng.chance(risk)) {
      _die(ctx, life, life.health <= 0 ? 'ill health' : 'old age');
      return;
    }
    if (age == 0) {
      life.addLog(ctx.year, 'You were born in ${ctx.persona.region}.', kind: 'start');
    }
    if (age == 3 || age == 13 || age == 20 || age == 30 || age == 45 || age == 65) {
      ctx.emit(EventTypes.lifeStageChanged, data: {
        'stage': life.stage(ctx.year).name,
        'age': age,
      });
      life.addLog(ctx.year, 'You are now ${life.stage(ctx.year).label.toLowerCase()}.', kind: 'stage');
    }
  }

  void _die(SimContext ctx, LifeState life, String cause) {
    if (!life.alive) return;
    life.deathYear = ctx.year;
    life.deathCause = cause;
    life.addLog(ctx.year, 'You died at ${life.age(ctx.year)} of $cause.', kind: 'death');
    ctx.unlock('full_life', 'Lived a whole life');
    ctx.emit(EventTypes.lifeEnded, data: {
      'age': life.age(ctx.year),
      'cause': cause,
    }, because: cause);
    ctx.emit(EventTypes.death, data: {'cause': cause, 'age': life.age(ctx.year)});
    ctx.note('You died at ${life.age(ctx.year)}. Cause: $cause.', cause: 'the end of a life');
  }

  void _money(SimContext ctx, LifeState life, int age) {
    // Once politics starts, the persona module owns the weekly wallet.
    if (life.politicsStarted) return;
    final persona = ctx.persona;
    if (age < 16) {
      if (age >= 6 && ctx.rng.chance(0.3)) persona.cash += 100;
      return;
    }
    final childrenCost = life.children.where((c) => c.age(ctx.year) < 18).length * 3200;
    final housing = life.home == 'mortgage' ? 7200 : (life.home == 'rented flat' ? 6000 : 3000);
    final living = 7000 + childrenCost + housing;
    final income = life.employed
        ? life.salary
        : (age >= 65 ? 14000 : (age >= 18 ? 6000 : 0));
    persona.cash += income - living;

    if (life.debt > 0) {
      final interest = (life.debt * 0.05).round();
      life.debt += interest;
    }
    if (persona.cash < 0) {
      life.debt += -persona.cash;
      persona.cash = 0;
      life.happiness = SimContext.clamp(life.happiness - 4, 0, 100);
      life.addLog(ctx.year, 'You went into debt to cover the year.', kind: 'money');
    }
    if (life.debt > 40000 && ctx.rng.chance(0.4)) {
      ctx.emit(EventTypes.debtCrisis, data: {'debt': life.debt});
      life.addLog(ctx.year, 'The debt became a problem you could not ignore.', kind: 'money');
    }
    if (life.debt > 60000 && persona.cash < 2000 && ctx.rng.chance(0.3)) {
      life.debt = 0;
      life.flags.add('bankrupt');
      life.home = 'rented flat';
      life.happiness = SimContext.clamp(life.happiness - 8, 0, 100);
      life.reputation = SimContext.clamp(life.reputation - 6, 0, 100);
      life.addLog(ctx.year, 'You were made bankrupt. The debt is gone and so is the house.',
          kind: 'money');
      ctx.note('Bankruptcy. The debt is cleared and the home is gone.', cause: 'debt');
    }
    if (life.debt == 0 && !life.flags.contains('debt_free')) {
      life.flags.add('debt_free');
      ctx.unlock('debt_free', 'Cleared every debt');
    }
  }

  void _prison(SimContext ctx, LifeState life) {
    final persona = ctx.persona;
    if (persona.inPrison) {
      if (ctx.tick >= persona.prisonReleaseWeek) {
        persona.inPrison = false;
        life.addLog(ctx.year, 'You were released from prison.', kind: 'crime');
        ctx.emit(EventTypes.releasedFromPrison, data: {});
      }
      return;
    }
    if (persona.criminalRecord > 55 && ctx.rng.chance(0.12)) {
      final weeks = 52 * ctx.rng.range(1, 3);
      ctx.emit(EventTypes.imprisoned, data: {'weeks': weeks}, because: 'a criminal record');
      life.addLog(ctx.year, 'You were sent to prison for ${weeks ~/ 52} year(s).', kind: 'crime');
      ctx.unlock('jailbird', 'Served time');
    }
  }

  void _family(SimContext ctx, LifeState life, int age) {
    for (final person in life.people) {
      if (!person.alive) continue;
      final personAge = person.age(ctx.year);
      final chance = person.relation == 'mother' || person.relation == 'father'
          ? (personAge < 65 ? 0.004 : 0.03 + (personAge - 65) * 0.008)
          : person.relation == 'sibling'
              ? (personAge < 60 ? 0.002 : 0.02 + (personAge - 60) * 0.006)
              : 0.002;
      if (ctx.rng.chance(chance.clamp(0.0, 0.6))) {
        person.alive = false;
        life.happiness = SimContext.clamp(life.happiness - 6, 0, 100);
        life.addLog(ctx.year, '${person.name} (${person.relation}) died at $personAge.',
            kind: 'family');
        if ((person.relation == 'mother' || person.relation == 'father') &&
            ctx.rng.chance(0.55)) {
          final inheritance = ctx.rng.range(4000, 24000);
          ctx.persona.cash += inheritance;
          life.addLog(ctx.year, 'You inherited \$$inheritance from ${person.name}.', kind: 'money');
          ctx.emit(EventTypes.inheritanceReceived, data: {'amount': inheritance});
        }
        if (person.relation == 'partner' || person.relation == 'spouse') {
          life.married = false;
          life.partnerId = null;
        }
      }
    }
    for (final child in life.children) {
      if (child.age(ctx.year) == 18) {
        life.addLog(ctx.year, '${child.name} turned 18 and started their own life.', kind: 'family');
        ctx.emit(EventTypes.childGrown, data: {'name': child.name});
      }
      if (child.age(ctx.year) == 25 && child.job == 'Unknown' && ctx.rng.chance(0.7)) {
        child.job = ctx.rng.pick(const ['Teacher', 'Nurse', 'Engineer', 'Shop owner', 'Clerk', 'Artist']);
      }
    }
  }

  void _milestones(SimContext ctx, LifeState life, int age) {
    if (age == 6 && life.education == 'none') {
      life.education = 'primary';
      life.addLog(ctx.year, 'You started school.', kind: 'school');
    }
    if (age == 12 && life.education == 'primary') {
      life.education = 'secondary';
      life.addLog(ctx.year, 'You started secondary school.', kind: 'school');
    }
    if (age == 18 && life.education == 'secondary') {
      life.addLog(ctx.year, 'You finished school.', kind: 'school');
    }
    if (age == 65 && life.employed) {
      _retire(ctx, life);
    }
    if (age == 80) ctx.unlock('long_life', 'Reached eighty');
    if (age == 18 && life.education != 'none') ctx.unlock('school_leaver', 'Finished school');
    if (age == 68 && !life.politicsStarted) {
      life.addLog(ctx.year, 'You reached retirement age with no political career.', kind: 'stage');
    }
    if (age == 16 && life.job == 'None' && life.education == 'secondary') {
      life.job = 'Student';
      life.employed = false;
    }
  }

  void _retire(SimContext ctx, LifeState life) {
    life.employed = false;
    life.job = 'Retired';
    life.salary = 0;
    life.home = life.home == 'family home' ? 'family home' : life.home;
    life.addLog(ctx.year, 'You retired.', kind: 'work');
    ctx.emit(EventTypes.lifeRetire, data: {'age': life.age(ctx.year)});
    ctx.note('You retired after a working life.');
  }

  void _offerEvent(SimContext ctx, LifeState life, int age) {
    if (ctx.state.pendingCards.any((c) => c.module == id)) return;
    final tags = life.tags(
      ctx.year,
      cash: ctx.persona.cash,
      fame: ctx.persona.fame,
      notoriety: ctx.persona.notoriety,
      criminal: ctx.persona.criminalRecord,
      region: ctx.persona.region,
    );
    final pool = fittingEvents(age: age, tags: tags, seen: life.seenEvents.toSet());
    if (pool.isEmpty) return;
    var total = 0;
    for (final event in pool) {
      total += event.weight;
    }
    var roll = ctx.rng.range(1, total);
    LifeEventDef? chosen;
    for (final event in pool) {
      roll -= event.weight;
      if (roll <= 0) {
        chosen = event;
        break;
      }
    }
    chosen ??= pool.first;
    life.seenEvents.add(chosen.id);
    life.addLog(ctx.year, chosen.title, kind: 'event');
    final options = <CardOption>[];
    for (var i = 0; i < chosen.options.length; i++) {
      final option = chosen.options[i];
      options.add(CardOption(
        id: 'o$i',
        label: option.label,
        hint: option.hint,
        outcome: option.outcome,
        deltas: option.deltas,
        emits: option.emits,
        requires: option.requires,
      ));
    }
    ctx.offerCard(DecisionCard(
      id: 'life_${chosen.id}_${ctx.year}',
      module: id,
      category: 'life',
      title: chosen.title,
      body: chosen.body,
      expiresTick: ctx.tick + 80,
      options: options,
    ));
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    final life = ctx.state.life;
    switch (action) {
      case 'startPolitics':
        if (life.politicsStarted) return true;
        if (life.age(ctx.year) < 18) {
          ctx.note('You are too young to join a party.');
          return true;
        }
        _startPolitics(ctx, life);
        return true;
      case 'retireNow':
        if (!life.employed || life.age(ctx.year) < 55) return true;
        _retire(ctx, life);
        return true;
      default:
        return false;
    }
  }

  void _startPolitics(SimContext ctx, LifeState life) {
    life.politicsStarted = true;
    life.politicsStartAge = life.age(ctx.year);
    if (ctx.persona.office.rank < 1) ctx.persona.office = Office.partyWorker;
    ctx.persona.officeSinceYear = ctx.year;
    life.addLog(ctx.year, 'You entered politics.', kind: 'politics');
    ctx.emit(EventTypes.politicsStarted, data: {'age': life.politicsStartAge});
    ctx.note('You joined the party and entered politics.', cause: 'your choice');
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final life = ctx.state.life;
    switch (event.type) {
      case EventTypes.death:
        if (life.alive) {
          life.deathYear = ctx.year;
          life.deathCause = event.str('cause');
          life.addLog(ctx.year, 'You died at ${life.age(ctx.year)}.', kind: 'death');
        }
      case EventTypes.lifeMarriage:
        if (life.partnerId == null) _addPartner(ctx, life, 'spouse');
        life.married = true;
        life.happiness = SimContext.clamp(life.happiness + 4, 0, 100);
        ctx.unlock('married', 'Got married');
        life.addLog(ctx.year, 'You married ${life.partner?.name ?? 'your partner'}.', kind: 'family');
      case EventTypes.lifePartner:
        if (life.partnerId == null) _addPartner(ctx, life, 'partner');
        life.addLog(ctx.year, 'You started a relationship with ${life.partner?.name ?? 'someone'}.',
            kind: 'family');
      case EventTypes.lifeChild:
        final child = LifePerson(
          id: 'child_${ctx.tick}_${ctx.rng.range(100, 999)}',
          name: '${ctx.rng.pick(_firstNames)} ${ctx.persona.name.split(' ').last}',
          relation: 'child',
          birthYear: ctx.year,
          closeness: 80,
          job: 'Child',
        );
        life.people.add(child);
        life.happiness = SimContext.clamp(life.happiness + 6, 0, 100);
        ctx.unlock('parent', 'Became a parent');
        life.addLog(ctx.year, 'Your child ${child.name} was born.', kind: 'family');
        ctx.emit(EventTypes.childBorn, data: {'name': child.name});
      case EventTypes.lifeJob:
        final title = event.str('title');
        final salary = event.n('salary').toInt();
        if (title == 'Unemployed' || salary == 0) {
          life.employed = false;
          life.job = title == 'Unemployed' ? 'Unemployed' : life.job;
        } else {
          life.employed = true;
          life.job = title;
          life.salary = salary;
          ctx.unlock('first_job', 'Got your first real job');
        }
        life.jobLevel = (life.jobLevel + 1).clamp(0, 9);
        life.addLog(ctx.year, 'Your work: $title.', kind: 'work');
      case EventTypes.lifeHome:
        life.home = event.str('home');
        final debt = event.n('debt').toInt();
        if (debt >= 0) life.debt = debt;
        if (life.home == 'mortgage' || life.home == 'house') {
          ctx.unlock('homeowner', 'Bought a home');
        }
        life.addLog(ctx.year, 'Your home: ${life.home}.', kind: 'money');
      case EventTypes.lifeCar:
        final name = event.str('name');
        if (name == 'none') {
          life.flags.remove('car');
        } else {
          if (!life.flags.contains('car')) life.flags.add('car');
        }
      case EventTypes.lifeDivorce:
        life.married = false;
        if (life.partnerId != null) {
          final old = life.partner;
          old?.relation = 'ex-partner';
          old?.closeness = SimContext.clamp((old.closeness) - 40, 0, 100);
        }
        life.partnerId = null;
        life.happiness = SimContext.clamp(life.happiness - 4, 0, 100);
        life.addLog(ctx.year, 'A relationship ended.', kind: 'family');
        ctx.emit(EventTypes.marriageEnded, data: {'year': ctx.year});
      case EventTypes.lifeAffair:
        life.happiness = SimContext.clamp(life.happiness + 2, 0, 100);
        life.reputation = SimContext.clamp(life.reputation - 4, 0, 100);
        life.addLog(ctx.year, 'You had an affair.', kind: 'family');
      case EventTypes.lifeEducation:
        final level = event.str('level');
        if (level.isNotEmpty) life.education = level;
        life.addLog(ctx.year, 'Your education: ${life.education}.', kind: 'school');
      case EventTypes.lifeFriend:
        final name = event.str('name');
        life.people.add(LifePerson(
          id: 'friend_${ctx.tick}_${ctx.rng.range(100, 999)}',
          name: name.isEmpty ? 'A friend' : name,
          relation: 'friend',
          birthYear: ctx.year - ctx.rng.range(0, 6),
          closeness: 70,
          job: 'Friend',
        ));
      case EventTypes.lifeHobby:
        final hobby = event.str('name');
        if (hobby.isNotEmpty && !life.hobbies.contains(hobby)) life.hobbies.add(hobby);
      case EventTypes.lifeCrime:
        final amount = event.n('amount').toInt();
        ctx.persona.criminalRecord = SimContext.clamp(ctx.persona.criminalRecord + amount, 0, 100);
        ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + amount ~/ 2, 0, 100);
        life.reputation = SimContext.clamp(life.reputation - amount, 0, 100);
        life.addLog(ctx.year, 'You broke the law.', kind: 'crime');
      case EventTypes.lifePrison:
        ctx.persona.inPrison = true;
        life.addLog(ctx.year, 'You were sent to prison.', kind: 'crime');
      case EventTypes.lifeIllness:
        life.health = SimContext.clamp(life.health - event.n('amount').toInt(), 0, 100);
      case EventTypes.lifeMove:
        final region = event.str('region');
        if (region.isNotEmpty) ctx.persona.region = region;
        life.addLog(ctx.year, 'You moved to ${ctx.persona.region}.', kind: 'home');
      case EventTypes.lifePolitics:
        if (!life.politicsStarted) _startPolitics(ctx, life);
      case EventTypes.lifeRetire:
        if (life.employed) _retire(ctx, life);
      case EventTypes.lifeDebt:
        life.debt = (life.debt + event.n('amount').toInt()).clamp(0, 500000);
      default:
        break;
    }
  }

  void _addPartner(SimContext ctx, LifeState life, String relation) {
    final person = LifePerson(
      id: 'partner_${ctx.tick}_${ctx.rng.range(100, 999)}',
      name: '${ctx.rng.pick(_firstNames)} ${ctx.rng.pick(_lastNames)}',
      relation: relation,
      birthYear: ctx.year - ctx.rng.range(life.age(ctx.year) - 5, life.age(ctx.year) + 5),
      closeness: 75,
      job: ctx.rng.pick(const ['Teacher', 'Nurse', 'Clerk', 'Engineer', 'Artist', 'Civil servant']),
    );
    life.people.add(person);
    life.partnerId = person.id;
  }
}

