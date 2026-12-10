import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../cast/cast_state.dart';
import '../persona/persona_state.dart';
import 'crime_state.dart';

/// Crime as a loop, not a card.
///
/// Board, plan, crew, preparation, execution, money, heat, arrest, lawyer,
/// trial and prison. Every step reads a named person or a district. The police
/// case grows in weeks and can reopen years later.
class CrimeModule extends SimModule {
  @override
  String get id => 'crime';

  @override
  int get order => 30;

  @override
  Set<String> get interests => {
        EventTypes.releasedFromPrison,
        EventTypes.plotExposed,
      };

  static const List<CrimeJob> board = [
    CrimeJob(
      id: 'pickpocket',
      name: 'A pocket in the crowd',
      kind: 'theft',
      districtId: 'old_town',
      description: 'A market crowd, a distracted tourist and a wallet with more cards than cash.',
      payout: 650,
      risk: 12,
      skill: 0,
    ),
    CrimeJob(
      id: 'smuggle',
      name: 'The Thursday van',
      kind: 'smuggling',
      districtId: 'docks',
      description: 'A container that is not on the manifest and a driver who is paid to be late.',
      payout: 10000,
      risk: 30,
      skill: 20,
    ),
    CrimeJob(
      id: 'fraud',
      name: 'A company that exists on paper',
      kind: 'fraud',
      districtId: 'rich_hill',
      description: 'Two invoices, one shell company, and a council clerk who does not check.',
      payout: 16000,
      risk: 38,
      skill: 32,
    ),
    CrimeJob(
      id: 'protection',
      name: 'The Tuesday collection',
      kind: 'protection',
      districtId: 'mill_quarter',
      description: 'Six shops, one envelope each. The owners know the routine better than you do.',
      payout: 6500,
      risk: 26,
      skill: 24,
    ),
    CrimeJob(
      id: 'drugs',
      name: 'A quiet flat in the estates',
      kind: 'drugs',
      districtId: 'outer_estates',
      description: 'A flat, a lock-up and a buyer who insists on meeting in person.',
      payout: 22000,
      risk: 48,
      skill: 40,
    ),
    CrimeJob(
      id: 'contract',
      name: 'A message delivered in person',
      kind: 'violence',
      districtId: 'docks',
      description: 'Not a murder. A warning with a broken hand at the end of it. Probably.',
      payout: 30000,
      risk: 60,
      skill: 52,
    ),
  ];

  @override
  void onTick(SimContext ctx) {
    if (ctx.persona.inPrison) return;
    if (ctx.persona.age(ctx.year) < 14) return;
    final crime = ctx.crime;

    _preparation(ctx, crime);
    _caseTick(ctx, crime);

    if (ctx.week == 1) {
      crime.heat = (crime.heat - 6).clamp(0, 100);
    }
  }

  void _preparation(SimContext ctx, CrimeState crime) {
    final plan = crime.plan;
    if (plan == null || plan.ready) return;
    if (ctx.persona.inPrison) return;
    plan.weeksLeft -= 1;
    plan.preparation = (plan.preparation + 9).clamp(0, 100);
    if (plan.weeksLeft <= 0) {
      plan.ready = true;
      ctx.note('The ${plan.jobName.toLowerCase()} is ready. Everything is in place. That is the '
          'part that always feels like a lie.', cause: 'two weeks of preparation');
      _writeCrewMessage(ctx, plan);
    }
  }

  void _writeCrewMessage(SimContext ctx, CrimePlan plan) {
    if (plan.crewIds.isEmpty) return;
    final person = ctx.people.byId(plan.crewIds.first);
    if (person == null) return;
    ctx.cast.addMessage(CastMessage(
      id: 'msg_crime_${ctx.tick}_${person.id}',
      fromId: person.id,
      year: ctx.year,
      week: ctx.week,
      kind: 'text',
      subject: 'Thursday is still Thursday',
      body: 'I am in. I want it on record that I said the driver looked at me too long. '
          'If this goes wrong, I was never there and you never met me. ${person.name}, ${ctx.year}.',
    ));
  }

  void _caseTick(SimContext ctx, CrimeState crime) {
    final caseFile = crime.caseFile;
    if (caseFile == null || caseFile.resolved) return;
    caseFile.weeksOpen += 1;
    if (caseFile.weeksOpen == 1) {
      caseFile.stage = 1;
      ctx.emit(EventTypes.crimeArrested, data: {
        'title': caseFile.title,
        'detective': caseFile.detectiveId,
      });
      ctx.note('A detective opened a file: ${caseFile.title}. Nobody has knocked yet.',
          cause: 'a case that will not close');
    }
    if (caseFile.weeksOpen == 2) {
      caseFile.stage = 2;
      caseFile.evidence = (caseFile.evidence + 12).clamp(0, 100);
      ctx.note('The charge sheet in the ${caseFile.title.toLowerCase()} case has your name on it.',
          cause: 'evidence, and a witness who talked');
    }
    if (caseFile.weeksOpen >= 4) _trial(ctx, crime, caseFile);
  }

  void _trial(SimContext ctx, CrimeState crime, CrimeCase caseFile) {
    final defence = switch (caseFile.lawyer) {
      'cheap' => 8,
      'good' => 22,
      'fixer' => 34,
      _ => 0,
    };
    final score = caseFile.evidence - defence + ctx.rng.range(-8, 9);
    caseFile
      ..resolved = true
      ..stage = 3;
    final guilty = score > 38;
    if (guilty) {
      final weeks = 26 + caseFile.evidence;
      crime.convictions += 1;
      ctx.persona
        ..inPrison = true
        ..prisonReleaseWeek = ctx.tick + weeks
        ..criminalRecord = SimContext.clamp(ctx.persona.criminalRecord + 12, 0, 100);
      caseFile.outcome = 'Guilty. ${weeks ~/ 4} months.';
      ctx.emit(EventTypes.crimeTrial, data: {
        'guilty': true,
        'weeks': weeks,
        'title': caseFile.title,
      });
      ctx.emit(EventTypes.imprisoned, data: {'weeks': weeks}, because: 'a guilty verdict');
      ctx.note('The ${caseFile.title.toLowerCase()} case ended with a guilty verdict. '
          '${weeks ~/ 4} months.', cause: 'evidence and a lawyer who was not good enough');
      if (ctx.persona.office.rank >= 2) {
        ctx.persona.office = Office.citizen;
        ctx.note('You lost the office with the verdict.', cause: 'the sentence');
      }
    } else {
      caseFile.outcome = 'Not guilty. The case collapsed.';
      crime.heat = (crime.heat + 8).clamp(0, 100);
      ctx.emit(EventTypes.crimeTrial, data: {
        'guilty': false,
        'title': caseFile.title,
      });
      ctx.note('The ${caseFile.title.toLowerCase()} case collapsed. The detective did not look surprised.',
          cause: 'not enough evidence');
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'startCrime':
        return _start(ctx, args);
      case 'executeCrime':
        return _execute(ctx);
      case 'hireLawyer':
        return _hireLawyer(ctx, args);
      default:
        return false;
    }
  }

  bool _start(SimContext ctx, Map<String, Object?> args) {
    if (ctx.persona.inPrison) return true;
    if (ctx.persona.age(ctx.year) < 14) return true;
    final crime = ctx.crime;
    if (crime.plan != null && !crime.plan!.ready) {
      ctx.note('You already have a job in preparation.');
      return true;
    }
    final job = board.where((j) => j.id == args['jobId']).firstOrNull;
    if (job == null) return true;
    if (ctx.persona.skill('streetwise') < job.skill) {
      ctx.note('You do not have the street knowledge for that job yet.');
      return true;
    }
    final approach = args['approach'] as String? ?? 'quiet';
    final crew = <String>[];
    final crewId = args['crewId'] as String?;
    if (crewId != null) {
      final person = ctx.people.byId(crewId);
      if (person != null && person.alive) crew.add(person.id);
    }
    crime.plan = CrimePlan(
      jobId: job.id,
      jobName: job.name,
      districtId: job.districtId,
      approach: approach,
      crewIds: crew,
      weeksLeft: approach == 'loud' ? 1 : 2,
    );
    ctx.emit(EventTypes.arcStarted, data: {'kind': 'crime', 'title': job.name});
    ctx.note('You started planning: ${job.name}. The ${ctx.city.byId(job.districtId)?.name ?? 'district'} '
        'does not know yet.', cause: 'a decision made in private');
    if (crew.isNotEmpty) {
      final person = ctx.people.byId(crew.first);
      if (person != null) {
        person
          ..mood = SimContext.clamp(person.mood + 4, 0, 100)
          ..bonds['player'] = SimContext.clamp((person.bonds['player'] ?? 0) + 8, -100, 100);
      }
    }
    return true;
  }

  bool _execute(SimContext ctx) {
    final crime = ctx.crime;
    final plan = crime.plan;
    if (plan == null || !plan.ready) {
      ctx.note('Nothing is ready yet.');
      return true;
    }
    final job = board.where((j) => j.id == plan.jobId).firstOrNull;
    if (job == null) return true;
    crime.plan = null;
    final district = ctx.city.byId(plan.districtId);
    final crewSkill = plan.crewIds.fold<int>(0, (sum, id) {
      final p = ctx.people.byId(id);
      if (p == null) return sum;
      return sum + p.threat ~/ 3;
    });
    final approachBonus = plan.approach == 'inside'
        ? 14
        : plan.approach == 'loud'
            ? 6
            : 10;
    final chance = 35 +
        ctx.persona.skill('streetwise') ~/ 2 +
        crewSkill +
        approachBonus +
        plan.preparation ~/ 4 -
        job.risk -
        (district?.policePresence ?? 40) ~/ 3 -
        crime.heat ~/ 3 +
        ctx.rng.range(-12, 12);
    final success = chance > 18;

    if (success) {
      final cut = plan.crewIds.isEmpty ? 0 : job.payout ~/ 5;
      final take = job.payout - cut;
      ctx.persona.cash += take;
      ctx.persona.notoriety = SimContext.clamp(ctx.persona.notoriety + job.risk ~/ 8, 0, 100);
      ctx.persona.skills['streetwise'] = SimContext.clamp(ctx.persona.skill('streetwise') + 2, 0, 100);
      crime
        ..jobsDone += 1
        ..heat = (crime.heat + job.risk ~/ 2).clamp(0, 100);
      if (district != null) district.crimeRate = (district.crimeRate + 1).clamp(0, 100);
      crime.history.add('${ctx.year}: ${job.name} went clean. \$$take.');
      ctx.emit(EventTypes.crimeCommitted, data: {
        'job': job.id,
        'severity': job.risk ~/ 12,
        'districtId': job.districtId,
        'take': take,
      });
      ctx.note('${job.name}: clean. You cleared \$$take and left a little heat behind.',
          cause: 'preparation, a crew and a district that looked away');
      if (crime.heat > 55 && ctx.rng.chance(0.35)) _openCase(ctx, crime, job);
    } else {
      crime
        ..arrests += 1
        ..heat = (crime.heat + 18).clamp(0, 100);
      crime.history.add('${ctx.year}: ${job.name} went wrong.');
      ctx.persona.criminalRecord = SimContext.clamp(ctx.persona.criminalRecord + 4, 0, 100);
      ctx.note('${job.name} went wrong. Someone talked before the van even stopped.',
          cause: 'a plan that did not survive contact');
      _openCase(ctx, crime, job);
    }
    return true;
  }

  void _openCase(SimContext ctx, CrimeState crime, CrimeJob job) {
    final detectives = ctx.people.living.where((p) => p.circle == 'law').toList();
    final detective = detectives.isEmpty ? null : ctx.rng.pick(detectives);
    crime.caseFile = CrimeCase(
      id: 'case_${ctx.tick}',
      title: 'the ${job.name.toLowerCase()}',
      detectiveId: detective?.id ?? '',
      evidence: 18 + job.risk ~/ 3,
    );
    if (detective != null) {
      detective
        ..threat = SimContext.clamp(detective.threat + 8, 0, 100)
        ..opinion = SimContext.clamp(detective.opinion - 15, -100, 100);
    }
  }

  bool _hireLawyer(SimContext ctx, Map<String, Object?> args) {
    final caseFile = ctx.crime.caseFile;
    if (caseFile == null || caseFile.resolved) return true;
    final quality = args['quality'] as String? ?? 'cheap';
    final cost = switch (quality) {
      'good' => 15000,
      'fixer' => 30000,
      _ => 2500,
    };
    if (ctx.persona.cash < cost) {
      ctx.note('You cannot cover the \$$cost fee.');
      return true;
    }
    ctx.persona.cash -= cost;
    caseFile.lawyer = quality;
    if (quality == 'fixer') {
      caseFile.evidence = (caseFile.evidence - 10).clamp(0, 100);
      ctx.persona.influence = SimContext.clamp(ctx.persona.influence - 2, 0, 100);
    }
    ctx.note('You hired a $quality lawyer for the ${caseFile.title.toLowerCase()} case. \$$cost.',
        cause: 'a case that needed an answer');
    return true;
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    if (event.type == EventTypes.releasedFromPrison) {
      ctx.crime.heat = (ctx.crime.heat + 10).clamp(0, 100);
    }
  }
}
