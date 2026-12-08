import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'security_state.dart';

/// Unrest, strikes, riots, terror, assassination and coups.
class SecurityModule extends SimModule {
  @override
  String get id => 'security';

  @override
  int get order => 55;

  @override
  Set<String> get interests => {
        EventTypes.billPassed,
        EventTypes.budgetPassed,
        EventTypes.austerity,
        EventTypes.recessionStarted,
        EventTypes.warDeclared,
        EventTypes.electionHeld,
        EventTypes.scandalExposed,
        EventTypes.imprisoned,
        EventTypes.coupAttempted,
        EventTypes.riotBrokeOut,
      };

  @override
  void onTick(SimContext ctx) {
    final sec = ctx.security;
    final eco = ctx.economy;

    final pressure = (eco.unemployment - 5) * 2.2 +
        (eco.inflation - 3) * 1.6 +
        (eco.inRecession ? 8 : 0) +
        (eco.austerityWeeks > 0 ? 7 : 0) +
        ctx.media.scandalPressure / 4;
    sec.unrest = SimContext.clamp(sec.unrest + ((pressure - sec.unrest) / 9).round(), 0, 100);
    sec.publicSafety = SimContext.clamp(
      sec.publicSafety + (sec.unrest > 55 ? -2 : 1),
      0,
      100,
    );

    if (sec.unrest > 45 && ctx.rng.chance(0.05)) {
      _spawnCrisis(ctx, kind: ctx.rng.chance(0.5) ? 'strike' : 'protest');
    }
    if (sec.unrest > 70 && ctx.rng.chance(0.06)) {
      _spawnCrisis(ctx, kind: 'riot');
    }
    if (sec.terrorThreat > 45 && ctx.rng.chance(0.03)) {
      _spawnCrisis(ctx, kind: 'terror');
    }

    _updateThreats(ctx);
    if (ctx.week % 10 == 0) _riskRolls(ctx);
  }

  void _spawnCrisis(SimContext ctx, {required String kind}) {
    final sec = ctx.security;
    final title = switch (kind) {
      'strike' => ctx.rng.pick(const [
        'TRANSPORT WORKERS WALK OUT',
        'NURSES BEGIN INDEFINITE ACTION',
        'TEACHERS STRIKE OVER PAY',
      ]),
      'protest' => ctx.rng.pick(const [
        'THOUSANDS MARCH ON THE CAPITAL',
        'STUDENTS OCCUPY THE MINISTRY',
        'PENSIONERS BLOCK THE AVENUE',
      ]),
      'riot' => ctx.rng.pick(const [
        'NIGHT OF RIOTS IN THREE CITIES',
        'SHOPS BURNED AFTER AUSTERITY VOTE',
      ]),
      _ => ctx.rng.pick(const [
        'BOMB ATTACK AT A TRANSIT HUB',
        'GUNMEN STORM A GOVERNMENT OFFICE',
      ]),
    };
    final crisis = Crisis(
      id: ctx.newId('crisis'),
      title: title,
      kind: kind,
      severity: ctx.rng.range(15, 45) + (kind == 'riot' ? 20 : 0),
      tickStarted: ctx.tick,
    );
    sec.crises.add(crisis);
    sec.unrest = SimContext.clamp(sec.unrest - 6, 0, 100);

    switch (kind) {
      case 'strike':
        ctx.emit(EventTypes.strikeStarted, data: {'title': title, 'severity': crisis.severity});
      case 'protest':
        ctx.emit(EventTypes.protestStarted, data: {'title': title, 'severity': crisis.severity});
      case 'riot':
        ctx.emit(EventTypes.riotBrokeOut, data: {'title': title, 'severity': crisis.severity});
        sec.publicSafety = SimContext.clamp(sec.publicSafety - 8, 0, 100);
      case 'terror':
        ctx.emit(EventTypes.terrorAttack, data: {'title': title, 'severity': crisis.severity});
      case 'disaster':
        ctx.emit(EventTypes.disaster, data: {'title': title, 'severity': crisis.severity});
    }
    ctx.note(title, cause: 'unrest at ${sec.unrest}');
  }

  void _updateThreats(SimContext ctx) {
    final sec = ctx.security;
    final p = ctx.persona;
    final exposure = p.fame / 2 + p.notoriety / 2 + sec.unrest / 3;
    sec.terrorThreat = SimContext.clamp(
      sec.terrorThreat + (ctx.diplomacy.atWar ? 2 : -1),
      0,
      100,
    );
    sec.assassinationRisk = SimContext.clamp(
      ((p.office.rank >= Office.minister.rank ? exposure / 3 : exposure / 10)).round(),
      0,
      100,
    );
    final military = ctx.diplomacy.byId('military')?.relation ?? 50;
    sec.coupRisk = SimContext.clamp(
      ((p.office == Office.president ? 8 : 0) +
              (p.approval < 30 ? 14 : 0) +
              (sec.unrest > 60 ? 12 : 0) +
              (military < 30 ? 10 : 0))
          .round(),
      0,
      100,
    );
  }

  void _riskRolls(SimContext ctx) {
    final sec = ctx.security;
    final p = ctx.persona;

    if (sec.assassinationRisk > 12 && ctx.rng.chance(sec.assassinationRisk / 2200)) {
      final survived = ctx.rng.chance(0.62 + p.health / 400);
      ctx.emit(EventTypes.assassinationAttempted,
          data: {'survived': survived, 'risk': sec.assassinationRisk});
      sec.survivedAttempts++;
      sec.assassinationRisk = SimContext.clamp(sec.assassinationRisk - 20, 0, 100);
      if (survived) {
        p.health = SimContext.clamp(p.health - 20, 0, 100);
        p.stress = SimContext.clamp(p.stress + 25, 0, 100);
        p.fame = SimContext.clamp(p.fame + 10, 0, 100);
        ctx.note('Someone tried to kill you. They missed. You did not sleep for a month.',
            cause: 'assassination attempt');
      } else {
        ctx.emit(EventTypes.death, data: {'cause': 'assassination', 'age': p.age(ctx.year)});
      }
    }

    if (sec.coupRisk > 30 && p.office == Office.president && ctx.rng.chance(sec.coupRisk / 3000)) {
      final success = ctx.rng.chance(sec.coupRisk / 120);
      ctx.emit(EventTypes.coupAttempted, data: {'success': success, 'risk': sec.coupRisk});
      if (success) {
        ctx.emit(EventTypes.fired, data: {'reason': 'overthrown'});
        ctx.emit(EventTypes.imprisoned, data: {'weeks': 78});
        ctx.note('The army moved at dawn. You were arrested in your office.', cause: 'coup');
      } else {
        ctx.note('A coup attempt collapsed. The ringleaders were arrested. So were you, briefly.',
            cause: 'coup attempt');
        sec.coupRisk = SimContext.clamp(sec.coupRisk - 25, 0, 100);
        p.mentalHealth = SimContext.clamp(p.mentalHealth - 15, 0, 100);
      }
    }
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final sec = ctx.security;
    switch (event.type) {
      case EventTypes.billPassed:
        final title = event.str('title');
        if (title.contains('Police')) sec.unrest = SimContext.clamp(sec.unrest + 5, 0, 100);
        if (title.contains('Union')) sec.unrest = SimContext.clamp(sec.unrest - 8, 0, 100);
        if (title.contains('Housing')) sec.unrest = SimContext.clamp(sec.unrest - 5, 0, 100);
        if (title.contains('Security')) sec.publicSafety = SimContext.clamp(sec.publicSafety + 4, 0, 100);
      case EventTypes.austerity:
        sec.unrest = SimContext.clamp(sec.unrest + 12, 0, 100);
      case EventTypes.recessionStarted:
        sec.unrest = SimContext.clamp(sec.unrest + 8, 0, 100);
        sec.terrorThreat = SimContext.clamp(sec.terrorThreat + 4, 0, 100);
      case EventTypes.warDeclared:
        sec.unrest = SimContext.clamp(sec.unrest + 10, 0, 100);
        sec.terrorThreat = SimContext.clamp(sec.terrorThreat + 12, 0, 100);
      case EventTypes.electionHeld:
        sec.unrest = SimContext.clamp(sec.unrest - 4, 0, 100);
      case EventTypes.scandalExposed:
        sec.unrest = SimContext.clamp(sec.unrest + event.n('severity') ~/ 10, 0, 100);
      case EventTypes.imprisoned:
        sec.unrest = SimContext.clamp(sec.unrest + 6, 0, 100);
      default:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'deployPolice':
        ctx.persona.cash -= 2000;
        if (ctx.persona.cash < 0) ctx.persona.cash = 0;
        ctx.security.unrest = SimContext.clamp(ctx.security.unrest - 10, 0, 100);
        ctx.security.publicSafety = SimContext.clamp(ctx.security.publicSafety + 4, 0, 100);
        ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 2, 0, 100);
        ctx.note('Police were deployed. The streets calmed; the cameras saw everything.');
        return true;
      case 'negotiateCrisis':
        if (ctx.security.active.isEmpty) return true;
        final crisis = ctx.security.active.first;
        final success = ctx.rng.chance(0.35 + ctx.persona.charisma / 250);
        crisis.resolved = success;
        if (success) {
          ctx.security.unrest = SimContext.clamp(ctx.security.unrest - 14, 0, 100);
          ctx.persona.approval = SimContext.clamp(ctx.persona.approval + 3, 0, 100);
          ctx.note('You negotiated an end to "${crisis.title}".', cause: 'negotiation');
        } else {
          crisis.severity = (crisis.severity + 8).clamp(0, 100);
          ctx.note('Talks over "${crisis.title}" collapsed.');
        }
        return true;
      default:
        return false;
    }
  }
}
