import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import 'conditions_state.dart';

/// National weather.
///
/// One or two conditions run at a time. They last weeks, not years, and they
/// leave a line in the chronicle when they arrive and when they lift. Events,
/// crime and the city read the tag list; the player feels them through prices,
/// messages and harder choices.
class ConditionsModule extends SimModule {
  @override
  String get id => 'conditions';

  @override
  int get order => 25;

  @override
  Set<String> get interests => {
        EventTypes.recessionStarted,
        EventTypes.boomStarted,
        EventTypes.strikeStarted,
        EventTypes.protestStarted,
        EventTypes.riotBrokeOut,
        EventTypes.warDeclared,
      };

  @override
  void onTick(SimContext ctx) {
    final slice = ctx.conditions;
    for (final condition in slice.conditions) {
      if (!condition.active) continue;
      condition.weeksLeft -= 1;
      if (condition.weeksLeft <= 0) {
        condition.active = false;
        ctx.note('${condition.title} lifted in ${ctx.year}. The city let out its breath.',
            cause: 'the condition ran its course');
        ctx.emit(EventTypes.conditionEnded, data: {'kind': condition.kind});
      } else if (condition.weeksLeft % 8 == 0) {
        _weeklyEffect(ctx, condition);
      }
    }

    if (ctx.week == 1 && slice.lastSpawnYear != ctx.year) {
      slice.lastSpawnYear = ctx.year;
      _maybeSpawn(ctx);
    }
  }

  void _weeklyEffect(SimContext ctx, Condition condition) {
    switch (condition.kind) {
      case 'recession':
        ctx.economy.growth = (ctx.economy.growth - 0.1).clamp(-12.0, 12.0);
        ctx.security.unrest = SimContext.clamp(ctx.security.unrest + 1, 0, 100);
      case 'housing':
        for (final d in ctx.city.districts) {
          d.rentIndex = (d.rentIndex + 2).clamp(40, 320);
          d.mood = (d.mood - 1).clamp(0, 100);
        }
      case 'strike':
        ctx.economy.growth = (ctx.economy.growth - 0.05).clamp(-12.0, 12.0);
        ctx.security.unrest = SimContext.clamp(ctx.security.unrest + 2, 0, 100);
      case 'crimeWave':
        for (final d in ctx.city.districts) {
          d.crimeRate = (d.crimeRate + 1).clamp(0, 100);
        }
      case 'epidemic':
        ctx.persona.health = SimContext.clamp(ctx.persona.health - 1, 0, 100);
        ctx.state.life.health = SimContext.clamp(ctx.state.life.health - 1, 0, 100);
      case 'flood':
        final d = ctx.city.byId('docks');
        if (d != null) d.mood = (d.mood - 1).clamp(0, 100);
      case 'blackout':
        final d = ctx.city.byId('outer_estates');
        if (d != null) d.mood = (d.mood - 1).clamp(0, 100);
      default:
        break;
    }
  }

  void _maybeSpawn(SimContext ctx) {
    final slice = ctx.conditions;
    if (slice.active.length >= 2) return;
    if (!ctx.rng.chance(0.38)) return;

    final kind = _pickKind(ctx);
    if (slice.has(kind)) return;
    final (title, text, severity) = _copy(kind, ctx);
    slice.conditions.add(Condition(
      id: 'cond_${ctx.year}_$kind',
      kind: kind,
      title: title,
      text: text,
      severity: severity,
      weeksLeft: ctx.rng.range(12, 44),
      startedYear: ctx.year,
      districtId: kind == 'flood' ? 'docks' : null,
    ));
    ctx.emit(EventTypes.conditionStarted, data: {
      'kind': kind,
      'title': title,
      'severity': severity,
    });
    ctx.note('$title. $text', cause: 'the country, not the player');
    if (severity >= 4 && ctx.rng.chance(0.5)) {
      ctx.emit(EventTypes.scandalExposed, data: {
        'title': title,
        'severity': 3,
        'world': true,
      });
    }
  }

  String _pickKind(SimContext ctx) {
    if (ctx.economy.inRecession) return ctx.rng.pick(const ['recession', 'housing', 'strike']);
    if (ctx.security.unrest > 55) return ctx.rng.pick(const ['unrest', 'strike', 'crimeWave']);
    return ctx.rng.pick(const [
      'housing',
      'strike',
      'crimeWave',
      'epidemic',
      'blackout',
      'flood',
      'warScare',
      'boom',
    ]);
  }

  (String, String, int) _copy(String kind, SimContext ctx) {
    final year = ctx.year;
    return switch (kind) {
      'recession' => (
          'The country slips into recession',
          'Orders fell for two quarters. The mill in ${ctx.city.byId('mill_quarter')?.name ?? 'the east'} '
              'is on short time. $year.',
          3,
        ),
      'boom' => (
          'A strange, loud boom',
          'Money is moving in ${ctx.city.byId('old_town')?.name ?? 'the centre'}. Rents follow it. '
              '$year.',
          2,
        ),
      'housing' => (
          'Rents rise again',
          'The average flat in ${ctx.city.byId('old_town')?.name ?? 'the capital'} costs more than a '
              'teacher earns in a month. The letters to the paper are angrier this year.',
          3,
        ),
      'strike' => (
          'The docks stop',
          'The crane drivers walked out at six. Nothing moved in ${ctx.city.byId('docks')?.name ?? 'the docks'} '
              'by eight. $year.',
          3,
        ),
      'unrest' => (
          'Nights of unrest',
          'Crowds gathered outside the council offices in ${ctx.city.byId('outer_estates')?.name ?? 'the estates'}. '
              'The police held the steps. $year.',
          4,
        ),
      'epidemic' => (
          'A bad winter virus',
          'The hospitals in ${ctx.persona.region} cancelled operations. The buses are half empty.',
          3,
        ),
      'crimeWave' => (
          'A crime wave',
          'Break-ins doubled in ${ctx.city.byId('mill_quarter')?.name ?? 'the north'}. The police '
              'blame staffing. Everyone else blames the police.',
          4,
        ),
      'blackout' => (
          'The lights go out',
          'A substation failed and took three streets with it. The same substation failed last year.',
          2,
        ),
      'flood' => (
          'The river comes over',
          'Water in the ground floors of ${ctx.city.byId('docks')?.name ?? 'the low streets'}. '
              'The council says the defences held. The photographs disagree.',
          4,
        ),
      'warScare' => (
          'A war scare',
          'Convoys moved north overnight. The foreign ministry called it an exercise. The markets '
              'did not believe it.',
          4,
        ),
      _ => ('Hard times', 'The year turned and the city felt it.', 2),
    };
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final slice = ctx.conditions;
    switch (event.type) {
      case EventTypes.recessionStarted:
        if (!slice.has('recession')) {
          slice.conditions.add(Condition(
            id: 'cond_econ_${ctx.year}',
            kind: 'recession',
            title: 'The recession is official',
            text: 'Two quarters of falling output. The word is finally in the papers.',
            severity: 3,
            weeksLeft: 36,
            startedYear: ctx.year,
          ));
        }
      case EventTypes.boomStarted:
        if (!slice.has('boom')) {
          slice.conditions.add(Condition(
            id: 'cond_boom_${ctx.year}',
            kind: 'boom',
            title: 'The boom reaches the high street',
            text: 'New shops, new cranes, and a queue for every flat.',
            severity: 2,
            weeksLeft: 36,
            startedYear: ctx.year,
          ));
        }
      case EventTypes.warDeclared:
        slice.conditions.add(Condition(
          id: 'cond_war_${ctx.year}',
          kind: 'warScare',
          title: 'War',
          text: 'The country is at war. Everything costs more and every choice is a loyalty test.',
          severity: 5,
          weeksLeft: 52,
          startedYear: ctx.year,
        ));
      default:
        break;
    }
  }
}
