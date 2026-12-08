import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../../core/state/game_state.dart';
import '../persona/persona_state.dart';
import 'office_state.dart';

/// Office-specific work.
///
/// Holding a rung changes the weekly loop: a mayor allocates a city budget and
/// watches services decay, an MP works a casework queue, a minister chases a
/// department target under fire, a leader manages a spill risk, a president
/// runs a cabinet and a list of live crises.
class OfficeModule extends SimModule {
  @override
  String get id => 'offices';

  @override
  int get order => 25;

  @override
  Set<String> get interests => {
        EventTypes.promotionGained,
        EventTypes.fired,
        EventTypes.demoted,
        EventTypes.scandalExposed,
        EventTypes.coalitionFormed,
        EventTypes.hungParliament,
        EventTypes.budgetPassed,
        EventTypes.recessionStarted,
        EventTypes.crisisStarted,
        EventTypes.officeSeek,
        EventTypes.billPassed,
        EventTypes.billFailed,
      };

  @override
  void onTick(SimContext ctx) {
    final office = ctx.office;
    final persona = ctx.persona;
    if (office.office != persona.office.name) {
      _adopt(ctx, persona.office);
    }
    office.weeksInOffice += 1;

    switch (persona.office) {
      case Office.mayor:
        _mayorTick(ctx);
      case Office.mp:
        _mpTick(ctx);
      case Office.minister:
        _ministerTick(ctx);
      case Office.partyLeader:
        _leaderTick(ctx);
      case Office.president:
        _presidentTick(ctx);
      default:
        break;
    }

    // An MP with real standing inside the party can be offered a ministry.
    if (persona.office == Office.mp &&
        ctx.parties.standing >= 50 &&
        ctx.week % 9 == 0 &&
        ctx.rng.chance(0.35)) {
      ctx.emit(EventTypes.promotionGained, data: {'to': 'minister'});
      ctx.note('The leader offered you a department.', cause: 'party standing and a vacant post');
    }

    if (office.caseworkOpen > 6) {
      office.neglect = SimContext.clamp(office.neglect + 2, 0, 100);
      if (office.neglect > 40 && ctx.week % 4 == 0) {
        ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 1, 0, 100);
        ctx.note('The constituency office has stopped answering the phone.',
            cause: 'open casework');
      }
    }
  }

  void _adopt(SimContext ctx, Office office) {
    final slice = ctx.office;
    slice.office = office.name;
    slice.weeksInOffice = 0;
    if (office == Office.minister) {
      slice.departmentName = _departmentFor(ctx);
    }
    if (office == Office.president && slice.cabinet.isEmpty) {
      for (final post in const [
        'Finance', 'Interior', 'Defence', 'Health', 'Transport', 'Foreign affairs',
      ]) {
        slice.cabinet.add(CabinetPost(
          id: 'cab_${post.toLowerCase().replaceAll(' ', '_')}',
          title: post,
          holderName: ctx.rng.pick(const [
            'Ade Balogun', 'Ruth Kessler', 'Ivan Petrov', 'Mira Sand', 'Tomas Valle', 'Elle Okafor',
          ]),
          partyId: ctx.parties.playerPartyId,
          competence: ctx.rng.range(35, 75),
          loyalty: ctx.rng.range(35, 70),
        ));
      }
    }
    ctx.emit(EventTypes.officeAdopted, data: {'office': office.name});
  }

  String _departmentFor(SimContext ctx) {
    final areas = ctx.state.legislature.bills.map((b) => b.category).toList();
    final pick = areas.isEmpty ? 'Transport' : ctx.rng.pick(areas);
    return 'Department of ${pick[0].toUpperCase()}${pick.substring(1)}';
  }

  // ---------------------------------------------------------------- mayor

  void _mayorTick(SimContext ctx) {
    final office = ctx.office;
    office.cityBudget = SimContext.clamp(office.cityBudget, 0, 200);
    final upkeep = 6;
    final funded = office.cityBudget ~/ 20;
    office.services.updateAll((name, value) {
      var next = value + (office.cityBudget >= 80 ? 1 : -2);
      next -= (name == 'Safety' && ctx.security.unrest > 50) ? 2 : 0;
      next -= (name == 'Housing' && ctx.economy.unemployment > 9) ? 1 : 0;
      next += funded > 3 ? 1 : 0;
      return SimContext.clamp(next, 0, 100);
    });
    office.cityBudget = SimContext.clamp(office.cityBudget - upkeep, 0, 200);
    office.reserves = SimContext.clamp(office.reserves + (office.cityBudget > 40 ? 2 : -1), 0, 100);
    office.approvalLocal = SimContext.clamp(
      office.approvalLocal + (office.servicesAverage >= 55 ? 2 : -2),
      0,
      100,
    );
    if (ctx.week % 8 == 0 && office.servicesAverage < 40) {
      ctx.emit(EventTypes.serviceCollapse, data: {'service': 'city services'});
      ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 4, 0, 100);
      ctx.note('A sinkhole opened on the main road. ${office.serviceVerdict}',
          cause: 'decaying services');
    }
  }

  // ---------------------------------------------------------------- MP

  void _mpTick(SimContext ctx) {
    final office = ctx.office;
    final arrivals = ctx.rng.range(0, 3);
    office.caseworkOpen = SimContext.clamp(office.caseworkOpen + arrivals, 0, 40);
    if (office.caseworkOpen == 0 && ctx.week % 6 == 0) {
      ctx.note('The constituency office is quiet. Your agent is suspicious.',
          cause: 'casework');
    }
  }

  // ---------------------------------------------------------------- minister

  void _ministerTick(SimContext ctx) {
    final office = ctx.office;
    final push = office.staff * 2 + office.approvalLocal ~/ 10;
    office.deptProgress = SimContext.clamp(office.deptProgress + push, 0, 150);
    office.blame = SimContext.clamp(office.blame - 1, 0, 100);
    if (office.deptProgress >= office.deptTarget && ctx.week % 4 == 0) {
      ctx.emit(EventTypes.departmentTargetMet, data: {
        'department': office.departmentName,
      });
      ctx.legacy.score += 1;
      ctx.note('${office.departmentName} met its target. The permanent secretary almost smiled.',
          cause: 'department delivery');
      office.deptProgress = 0;
      office.deptTarget = SimContext.clamp(office.deptTarget + 10, 20, 120);
    }
    if (ctx.week % 12 == 0 && ctx.rng.chance(0.4)) {
      ctx.emit(EventTypes.ministerBlamed, data: {'department': office.departmentName});
      office.blame = SimContext.clamp(office.blame + 15, 0, 100);
      ctx.note('A failure inside your department is now your failure.',
          cause: 'the department is yours');
    }
  }

  // ---------------------------------------------------------------- leader

  void _leaderTick(SimContext ctx) {
    final office = ctx.office;
    var risk = 10;
    risk += (50 - ctx.parties.standing) ~/ 2;
    risk += (50 - ctx.parties.discipline) ~/ 3;
    risk += ctx.state.media.scandalPressure ~/ 8;
    risk += office.whipsUsed;
    office.spillRisk = SimContext.clamp(risk, 0, 100);
    if (office.spillRisk > 65 && ctx.week % 8 == 0 && ctx.rng.chance(0.25)) {
      ctx.emit(EventTypes.leadershipSpill, data: {'won': false});
      ctx.parties.isLeader = false;
      ctx.persona.office = Office.mp;
      ctx.note('The backbenchers moved against you. The vote was lost before it was called.',
          cause: 'leadership spill');
    }
  }

  // ---------------------------------------------------------------- president

  void _presidentTick(SimContext ctx) {
    final office = ctx.office;
    if (office.crises.isEmpty && ctx.week % 6 == 0 && ctx.rng.chance(0.5)) {
      final crisis = ctx.rng.pick(const [
        'A national fuel shortage',
        'A border incident',
        'A hospital system in collapse',
        'A banking scare',
        'A flood in the southern districts',
      ]);
      office.crises.add(crisis);
      ctx.emit(EventTypes.crisisStarted, data: {'title': crisis});
      ctx.note('Crisis: $crisis. The cabinet meets in an hour.', cause: 'the country');
    }
    for (final crisis in List<String>.from(office.crises)) {
      if (ctx.rng.chance(0.1)) {
        office.crises.remove(crisis);
        ctx.emit(EventTypes.crisisWorsened, data: {'title': crisis});
        ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 3, 0, 100);
        ctx.note('$crisis got worse while the cabinet argued.', cause: 'crisis ignored');
      }
    }
    if (office.coalitionGovernment) {
      ctx.parties.discipline = SimContext.clamp(ctx.parties.discipline - 1, 0, 100);
    }
  }

  // ---------------------------------------------------------------- actions

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    final office = ctx.office;
    if (action == 'mayorAllocate') {
      if (ctx.persona.office != Office.mayor) return true;
      final service = args['service'] as String?;
      final amount = (args['amount'] as num?)?.toInt() ?? 10;
      if (service == null || !office.services.containsKey(service)) return true;
      if (office.cityBudget < amount) {
        ctx.note('The budget is already committed.');
        return true;
      }
      office.cityBudget -= amount;
      office.services[service] = SimContext.clamp((office.services[service] ?? 50) + amount ~/ 2, 0, 100);
      ctx.emit(EventTypes.budgetAllocated, data: {'service': service, 'amount': amount});
      ctx.note('You moved $amount into $service.', cause: 'mayoral budget');
      return true;
    }
    if (action == 'mayorRaiseTax') {
      if (ctx.persona.office != Office.mayor) return true;
      office.cityBudget = SimContext.clamp(office.cityBudget + 20, 0, 200);
      office.approvalLocal = SimContext.clamp(office.approvalLocal - 6, 0, 100);
      ctx.note('You raised the city levy. The budget is healthier, the street is not.',
          cause: 'you chose the levy');
      return true;
    }
    if (action == 'casework') {
      if (ctx.persona.office != Office.mp) return true;
      if (office.caseworkOpen <= 0) return true;
      office.caseworkOpen -= 1;
      office.caseworkClosed += 1;
      office.neglect = SimContext.clamp(office.neglect - 4, 0, 100);
      ctx.persona.approval = SimContext.clamp(ctx.persona.approval + 1, 0, 100);
      ctx.persona.stress = SimContext.clamp(ctx.persona.stress + 1, 0, 100);
      ctx.note('You closed a case for a constituent. They will vote for you.',
          cause: 'casework');
      return true;
    }
    if (action == 'localFavour') {
      if (ctx.persona.office != Office.mp) return true;
      if (ctx.persona.influence < 1) return true;
      ctx.persona.influence -= 1;
      office.favoursDone += 1;
      office.approvalLocal = SimContext.clamp(office.approvalLocal + 3, 0, 100);
      ctx.patronage.cronyism = SimContext.clamp(ctx.patronage.cronyism + 1, 0, 100);
      ctx.note('You got the council to fix a pavement in a marginal street.',
          cause: 'local favour');
      return true;
    }
    if (action == 'deptPush') {
      if (ctx.persona.office != Office.minister) return true;
      final cost = 2;
      if (ctx.persona.influence < cost) return true;
      ctx.persona.influence -= cost;
      office.deptProgress = SimContext.clamp(office.deptProgress + 15, 0, 150);
      ctx.persona.stress = SimContext.clamp(ctx.persona.stress + 3, 0, 100);
      ctx.note('You pushed the department. Two directors resigned quietly.',
          cause: 'ministerial pressure');
      return true;
    }
    if (action == 'hireStaff') {
      if (ctx.persona.office != Office.minister) return true;
      if (ctx.persona.cash < 1200) return true;
      ctx.persona.cash -= 1200;
      office.staff = SimContext.clamp(office.staff + 1, 0, 12);
      ctx.note('You brought in a special adviser.', cause: 'you paid for one');
      return true;
    }
    if (action == 'defendDepartment') {
      if (ctx.persona.office != Office.minister) return true;
      office.blame = SimContext.clamp(office.blame - 12, 0, 100);
      ctx.media.pressRelations = SimContext.clamp(ctx.media.pressRelations - 1, 0, 100);
      ctx.note('You defended the department on the morning round.',
          cause: 'you took the questions');
      return true;
    }
    if (action == 'whip') {
      if (ctx.persona.office != Office.partyLeader) return true;
      if (ctx.persona.influence < 2) return true;
      ctx.persona.influence -= 2;
      office.whipsUsed += 1;
      ctx.parties.discipline = SimContext.clamp(ctx.parties.discipline + 6, 0, 100);
      ctx.note('The whips went out.', cause: 'you sent them');
      return true;
    }
    if (action == 'cabinetMeeting') {
      if (ctx.persona.office != Office.president) return true;
      for (final post in office.cabinet) {
        post.competence = SimContext.clamp(post.competence + 1, 0, 100);
      }
      ctx.parties.discipline = SimContext.clamp(ctx.parties.discipline + 2, 0, 100);
      ctx.note('The cabinet met. Nobody leaked anything for two whole days.',
          cause: 'cabinet discipline');
      return true;
    }
    if (action == 'handleCrisis') {
      if (ctx.persona.office != Office.president) return true;
      if (office.crises.isEmpty) return true;
      final crisis = office.crises.removeAt(0);
      office.crisisHandled += 1;
      final competence = ctx.persona.competence;
      if (ctx.rng.chance(0.35 + competence * 0.5)) {
        ctx.persona.approval = SimContext.clamp(ctx.persona.approval + 4, 0, 100);
        ctx.legacy.score += 2;
        ctx.note('You handled $crisis. The press called it steady.',
            cause: 'competent crisis response');
      } else {
        ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 5, 0, 100);
        ctx.note('$crisis was handled badly. The clip is everywhere.',
            cause: 'crisis response');
      }
      return true;
    }
    if (action == 'seekOffice') {
      final target = args['office'] as String? ?? '';
      final rung = rungFor(ctx, target);
      if (!rung.met) {
        ctx.note('You do not meet the requirement: ${rung.requirement}',
            cause: 'office requirements');
        return true;
      }
      ctx.emit(EventTypes.officeSeek, data: {'office': target});
      return true;
    }
    return false;
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    switch (event.type) {
      case EventTypes.promotionGained:
        final to = event.str('to');
        final office = switch (to) {
          'councillor' => Office.councillor,
          'mayor' => Office.mayor,
          'mp' => Office.mp,
          'minister' => Office.minister,
          'partyLeader' => Office.partyLeader,
          'president' => Office.president,
          _ => null,
        };
        if (office == null) break;
        if (office.rank > ctx.persona.office.rank) {
          ctx.persona.office = office;
          ctx.persona.officeSinceYear = ctx.year;
          _adopt(ctx, office);
          ctx.unlock('rung_${office.name}', 'Reached ${office.title}');
        }
      case EventTypes.fired:
      case EventTypes.demoted:
        final fallback = switch (ctx.persona.office) {
          Office.president => Office.mp,
          Office.partyLeader => Office.mp,
          Office.minister => Office.mp,
          Office.mp => Office.councillor,
          Office.mayor => Office.councillor,
          Office.councillor => Office.partyWorker,
          _ => Office.citizen,
        };
        ctx.persona.office = fallback;
        _adopt(ctx, fallback);
      case EventTypes.hungParliament:
        ctx.office.office = Office.president.name;
      case EventTypes.coalitionFormed:
        ctx.office
          ..coalitionGovernment = true
          ..coalitionPartnerId = event.str('partyId');
      case EventTypes.scandalExposed:
        ctx.office.blame = SimContext.clamp(ctx.office.blame + event.n('severity') ~/ 4, 0, 100);
      default:
        break;
    }
  }
}

/// The ladder as the player sees it: requirement, unique mechanic, whether the
/// requirement is met right now.
List<OfficeRung> ladderFor(SimContext ctx) => ladderForState(ctx.state);

List<OfficeRung> ladderForState(GameState state) {
  final persona = state.persona;
  final standing = state.parties.standing;
  final isLeader = state.parties.isLeader;
  return [
    OfficeRung(
      'councillor',
      'Ward councillor',
      'Party standing 15',
      'Win a ward and hold it for four years',
      standing >= 15,
    ),
    OfficeRung(
      'mayor',
      'Mayor',
      'A council seat and party standing 30',
      'Run a city budget; services decay or improve',
      persona.office.rank >= Office.councillor.rank && standing >= 30,
    ),
    OfficeRung(
      'mp',
      'Member of Parliament',
      'Party standing 25, fame 8',
      'Casework queue and local favours',
      standing >= 25 && persona.fame >= 8,
    ),
    OfficeRung(
      'minister',
      'Minister',
      'A seat and party standing 45',
      'A department with targets, staff and blame',
      persona.office.rank >= Office.mp.rank && standing >= 45,
    ),
    OfficeRung(
      'partyLeader',
      'Party leader',
      'Win a leadership ballot',
      'Factions, whips and spill risk',
      isLeader,
    ),
    OfficeRung(
      'president',
      'President',
      'Lead a party and win the country',
      'Cabinet, crises and the country',
      isLeader && persona.office.rank >= Office.mp.rank,
    ),
  ];
}

OfficeRung rungFor(SimContext ctx, String office) {
  final rungs = ladderFor(ctx);
  for (final rung in rungs) {
    if (rung.id == office) return rung;
  }
  return rungs.first;
}
