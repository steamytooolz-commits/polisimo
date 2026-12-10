import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../cast/cast_state.dart';
import '../people/people_state.dart';
import '../persona/persona_state.dart';
import 'plot_state.dart';

/// Plots, in both directions.
///
/// A named person with a reason can plan against the player. The player can plan
/// against someone else. Every plot has agents, weeks of preparation, a growing
/// discovery risk and a fallout that creates permanent enemies.
class PlotModule extends SimModule {
  @override
  String get id => 'plots';

  @override
  int get order => 32;

  @override
  Set<String> get interests => {
        EventTypes.castFellOut,
        EventTypes.scandalExposed,
        EventTypes.personDied,
        EventTypes.lifeEnded,
      };

  @override
  void onTick(SimContext ctx) {
    if (ctx.week == 1) _maybeStartNpcPlot(ctx);
    _tickPlots(ctx);
  }

  void _maybeStartNpcPlot(SimContext ctx) {
    if (ctx.plots.againstPlayer.isNotEmpty) return;
    final hostile = ctx.people.living
        .where((p) => p.opinion <= -40 && p.alive && !p.retired)
        .toList();
    if (hostile.isEmpty) return;
    if (!ctx.rng.chance(0.12 + ctx.persona.notoriety / 500)) return;
    final plotter = ctx.rng.pick(hostile);
    final agents = <String>[];
    for (final entry in plotter.bonds.entries) {
      if (entry.value < 30) continue;
      final agent = ctx.people.byId(entry.key);
      if (agent != null && agent.alive) agents.add(agent.id);
    }
    if (agents.isEmpty && ctx.people.living.length > 2) {
      final other = ctx.rng.pick(ctx.people.living.where((p) => p.id != plotter.id).toList());
      agents.add(other.id);
    }
    final kind = plotter.threat > 60 ? 'murder' : (plotter.threat > 50 ? 'sabotage' : 'blackmail');
    final plot = Plot(
      id: 'plot_${ctx.year}_${plotter.id}',
      plotterId: plotter.id,
      targetId: 'player',
      kind: kind,
      motive: '${plotter.name} blames you for what happened in ${ctx.year - 1}.',
      agentIds: agents,
      step: 0,
      stepsTotal: kind == 'murder' ? 6 : 4,
      risk: 18,
      year: ctx.year,
    );
    ctx.plots.plots.add(plot);
    ctx.emit(EventTypes.plotStarted, data: {
      'plotter': plotter.id,
      'target': 'player',
      'kind': kind,
      'secret': true,
    });
    ctx.note('Something moved in the dark. You do not know what yet.',
        cause: 'a grudge with a date');
    // A warning reaches the player only if someone close is willing to talk.
    final ally = ctx.people.living
        .where((p) => p.opinion > 40 && p.id != plotter.id)
        .toList();
    if (ally.isNotEmpty && ctx.rng.chance(0.55)) {
      final friend = ctx.rng.pick(ally);
      ctx.cast.addMessage(CastMessage(
        id: 'msg_plot_warn_${ctx.tick}',
        fromId: friend.id,
        year: ctx.year,
        week: ctx.week,
        kind: 'warning',
        subject: 'Do not go to the usual place',
        body: '${plotter.name} has been asking about your routine. Not loudly. The kind of '
            'asking where someone writes down times. I do not know what it is. I know I would '
            'not be alone this month if I were you. \$${ctx.year}.',
      ));
    }
  }

  void _tickPlots(SimContext ctx) {
    for (final plot in ctx.plots.active) {
      plot.step += 1;
      plot.risk = (plot.risk + 4).clamp(0, 100);
      if (!plot.discovered && ctx.rng.chance(plot.risk / 220)) {
        plot.discovered = true;
        ctx.plots.plotsFoiled += 1;
        ctx.emit(EventTypes.plotExposed, data: {
          'plotId': plot.id,
          'plotter': plot.plotterId,
          'kind': plot.kind,
        });
        ctx.note('A plot was uncovered before it could land. The file has ${_name(ctx, plot.plotterId)}\'s '
            'name in it.', cause: 'someone talked');
        if (plot.plotterId != 'player') {
          final plotter = ctx.people.byId(plot.plotterId);
          if (plotter != null) {
            plotter
              ..opinion = SimContext.clamp(plotter.opinion - 25, -100, 100)
              ..threat = SimContext.clamp(plotter.threat + 5, 0, 100);
          }
        }
        continue;
      }
      if (plot.step >= plot.stepsTotal) _resolve(ctx, plot);
    }
    ctx.plots.plots.removeWhere((p) => p.done && p.year < ctx.year - 4);
    if (ctx.plots.plots.length > 20) {
      ctx.plots.plots.removeRange(0, ctx.plots.plots.length - 20);
    }
  }

  void _resolve(SimContext ctx, Plot plot) {
    plot
      ..done = true
      ..outcome = 'It landed.';
    ctx.plots.plotsLanded += 1;
    if (plot.targetId == 'player') {
      _landOnPlayer(ctx, plot);
    } else {
      _landOnPerson(ctx, plot);
    }
  }

  void _landOnPlayer(SimContext ctx, Plot plot) {
    final plotter = ctx.people.byId(plot.plotterId);
    switch (plot.kind) {
      case 'murder':
        final survived = ctx.rng.chance(0.35 + ctx.persona.health / 250);
        if (survived) {
          ctx.persona.health = SimContext.clamp(ctx.persona.health - 24, 0, 100);
          ctx.persona.stress = SimContext.clamp(ctx.persona.stress + 25, 0, 100);
          ctx.note('Someone tried to kill you. You are alive, and you know who paid for it.',
              cause: 'a plot that nearly landed');
          ctx.emit(EventTypes.assassinationAttempted, data: {'by': plot.plotterId});
        } else {
          ctx.persona.health = 0;
          ctx.emit(EventTypes.death, data: {
            'cause': 'a plot in ${ctx.year}',
            'age': ctx.persona.age(ctx.year),
            'plot': true,
          });
          ctx.note('The plot landed. ${plotter?.name ?? 'Someone'} got what they wanted.',
              cause: 'a grudge with a date');
        }
      case 'blackmail':
        final demand = 1200 + ctx.persona.fame * 120;
        ctx.persona.cash = (ctx.persona.cash - demand).clamp(0, 99999999);
        ctx.persona.stress = SimContext.clamp(ctx.persona.stress + 15, 0, 100);
        ctx.emit(EventTypes.blackmailUsed, data: {
          'personId': plot.plotterId,
          'amount': demand,
        });
        ctx.note('${plotter?.name ?? 'Someone'} called in the favour with a price: \$$demand.',
            cause: 'the thing they knew');
      case 'framing':
        ctx.persona.criminalRecord = SimContext.clamp(ctx.persona.criminalRecord + 14, 0, 100);
        ctx.emit(EventTypes.crimeArrested, data: {'title': 'a frame in ${ctx.year}'});
        ctx.note('The evidence appeared before the crime did. Someone built this carefully.',
            cause: 'a plot that used the police');
      default:
        ctx.persona.office = Office.citizen;
        ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + 20, 0, 100);
        ctx.emit(EventTypes.scandalExposed, data: {
          'title': 'The ${plotter?.name ?? 'quiet'} file',
          'severity': 18,
          'leak': true,
        });
        ctx.note('The story broke and the office went with it.', cause: 'a plot that used the press');
    }
  }

  void _landOnPerson(SimContext ctx, Plot plot) {
    final target = ctx.people.byId(plot.targetId);
    if (target == null || !target.alive) return;
    if (plot.kind == 'murder') {
      target.alive = false;
      target.health = 0;
      ctx.people.deaths += 1;
      ctx.emit(EventTypes.personDied, data: {
        'personId': target.id,
        'name': target.name,
        'age': target.age(ctx.year),
        'cause': 'a plot in ${ctx.year}',
      });
      // The target's people become enemies for good.
      for (final entry in target.bonds.entries) {
        if (entry.value < 20) continue;
        final friend = ctx.people.byId(entry.key);
        if (friend == null) continue;
        friend.opinion = SimContext.clamp(friend.opinion - 60, -100, 100);
        friend.remember(MemoryEntry(
          year: ctx.year,
          week: ctx.week,
          text: 'You were part of what happened to ${target.name} in ${ctx.year}.',
          delta: -60,
          kind: 'murder',
        ));
      }
      ctx.note('${target.name} is dead. The people who loved them will remember your name.',
          cause: 'a plot that landed');
    } else {
      target.power = SimContext.clamp(target.power - 20, 0, 100);
      target.mood = SimContext.clamp(target.mood - 25, 0, 100);
      ctx.note('${target.name} was damaged by a story that came from nowhere.',
          cause: 'a plot that used the press');
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    // Investigate all is the screen-level action; single plots keep their id.
    switch (action) {
      case 'startPlot':
        return _startPlot(ctx, args);
      case 'investigatePlot':
        return _investigate(ctx, args);
      case 'investigatePlots':
        return _investigateAny(ctx);
      case 'abandonPlot':
        final id = args['plotId'] as String?;
        ctx.plots.plots.removeWhere((p) => p.id == id);
        ctx.note('You stopped the plan before it became a fact.');
        return true;
      default:
        return false;
    }
  }

  bool _startPlot(SimContext ctx, Map<String, Object?> args) {
    if (ctx.persona.age(ctx.year) < 18) return true;
    final kind = args['kind'] as String? ?? 'sabotage';
    final targetId = args['targetId'] as String?;
    final target = ctx.people.byId(targetId);
    if (target == null || !target.alive) return true;
    if (ctx.plots.plots.any((p) => p.plotterId == 'player' && !p.done)) {
      ctx.note('You already have a plan running. One at a time.');
      return true;
    }
    final cost = switch (kind) {
      'murder' => 12000,
      'framing' => 5000,
      _ => 1500,
    };
    if (ctx.persona.cash < cost) {
      ctx.note('The plan needs \$$cost and you do not have it.');
      return true;
    }
    if (ctx.persona.ruthlessness < 30 && kind == 'murder') {
      ctx.note('You cannot make yourself say the words yet.');
      return true;
    }
    ctx.persona
      ..cash -= cost
      ..ruthlessness = SimContext.clamp(ctx.persona.ruthlessness + (kind == 'murder' ? 6 : 2), 0, 100);
    final agents = <String>[];
    final agentId = args['agentId'] as String?;
    if (agentId != null) {
      final agent = ctx.people.byId(agentId);
      if (agent != null && agent.alive) agents.add(agent.id);
    }
    ctx.plots.plots.add(Plot(
      id: 'plot_player_${ctx.tick}',
      plotterId: 'player',
      targetId: target.id,
      kind: kind,
      motive: 'You decided ${target.name} had to be moved.',
      agentIds: agents,
      stepsTotal: kind == 'murder' ? 6 : 4,
      risk: 14,
      year: ctx.year,
    ));
    ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + 3, 0, 100);
    ctx.note('You started a plan against ${target.name}. It will take weeks. It may take more than that.',
        cause: 'a decision made in private');
    return true;
  }

  bool _investigateAny(SimContext ctx) {
    final hidden = ctx.plots.active.where((p) => p.targetId == 'player').toList();
    if (hidden.isEmpty) {
      ctx.note('Your researcher found nothing. That is not the same as safety.');
      return true;
    }
    if (ctx.persona.influence < 2) {
      ctx.note('A researcher costs two influence.');
      return true;
    }
    ctx.persona.influence -= 2;
    final plot = hidden.first;
    plot.discovered = true;
    ctx.plots.plotsFoiled += 1;
    ctx.emit(EventTypes.plotExposed, data: {'plotId': plot.id, 'by': 'player'});
    ctx.note('The researcher came back with a name: ${_name(ctx, plot.plotterId)}.',
        cause: 'two influence and a paper trail');
    return true;
  }

  bool _investigate(SimContext ctx, Map<String, Object?> args) {
    final id = args['plotId'] as String?;
    final plot = ctx.plots.plots.where((p) => p.id == id).firstOrNull;
    if (plot == null) return true;
    if (ctx.persona.influence < 2) {
      ctx.note('An investigation costs influence you do not have.');
      return true;
    }
    ctx.persona.influence -= 2;
    plot.discovered = true;
    ctx.plots.plotsFoiled += 1;
    ctx.emit(EventTypes.plotExposed, data: {'plotId': plot.id, 'by': 'player'});
    ctx.note('You paid for answers. The plot has a name now: ${_name(ctx, plot.plotterId)}.',
        cause: 'two influence and a quiet researcher');
    return true;
  }

  String _name(SimContext ctx, String id) => ctx.people.byId(id)?.name ?? 'someone';
}
