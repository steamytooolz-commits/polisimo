import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/difficulty.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'relationship_state.dart';

/// Family, mentors, rivals. NPCs live their own lives: they age, drift, betray
/// and die on a schedule the player cannot fully control.
class RelationshipModule extends SimModule {
  @override
  String get id => 'relationships';

  @override
  int get order => 20;

  @override
  Set<String> get interests => {
        EventTypes.scandalExposed,
        EventTypes.imprisoned,
        EventTypes.releasedFromPrison,
        EventTypes.promotionGained,
        EventTypes.electionWon,
        EventTypes.electionLost,
        EventTypes.billPassed,
        EventTypes.billFailed,
        EventTypes.npcScandal,
        EventTypes.yearEnded,
        EventTypes.death,
      };

  @override
  void onTick(SimContext ctx) {
    if (!ctx.persona.alive) return;
    final rel = ctx.relationships;

    for (final npc in rel.living) {
      final idle = ctx.tick - npc.lastInteractionTick;
      if (idle > 16) {
        npc.affection = SimContext.clamp(npc.affection - 1, 0, 100);
        if (!npc.isHostile) npc.loyalty = SimContext.clamp(npc.loyalty - 1, 0, 100);
      }
      if (npc.isHostile && ctx.rng.chance(0.02 * ctx.state.difficulty.rivalAggression)) {
        _rivalMove(ctx, npc);
      }
      if (!npc.isHostile && npc.loyalty < 18 && npc.power > 30 && ctx.rng.chance(0.06)) {
        _betrayal(ctx, npc);
      }
    }

    if (ctx.week == 1) _birthdaysAndDeaths(ctx);
    if (ctx.week % 6 == 0) _familyDrift(ctx);
    if (ctx.week % 9 == 0) _offerStoryCard(ctx);
  }

  void _familyDrift(SimContext ctx) {
    final rel = ctx.relationships;
    final spouse = rel.byRole(NpcRoles.spouse);
    if (spouse == null) return;
    final pressure = ctx.persona.office.rank >= OfficePressure.threshold ? 4 : 1;
    rel.marriageTension = SimContext.clamp(
      rel.marriageTension + pressure + (ctx.persona.stress > 60 ? 3 : 0) - 1,
      0,
      100,
    );
    if (rel.marriageTension > 80 && ctx.rng.chance(0.12)) {
      rel.marriageTension = SimContext.clamp(rel.marriageTension - 30, 0, 100);
      spouse.loyalty = SimContext.clamp(spouse.loyalty - 15, 0, 100);
      ctx.note('${spouse.name} moved into the spare room.');
      ctx.emit(EventTypes.relationshipBetrayed, data: {'npcId': spouse.id, 'kind': 'marriage'});
    }
  }

  void _birthdaysAndDeaths(SimContext ctx) {
    final rel = ctx.relationships;
    for (final npc in rel.npcs) {
      if (!npc.alive) continue;
      npc.age += 1;
      final deathChance = npc.age < 55
          ? 0.002
          : npc.age < 70
              ? 0.012
              : npc.age < 82
                  ? 0.035
                  : 0.09;
      if (ctx.rng.chance(deathChance)) {
        npc.alive = false;
        ctx.emit(EventTypes.npcDied, data: {'npcId': npc.id, 'name': npc.name, 'age': npc.age});
        ctx.note('${npc.name} died at ${npc.age}.');
        if (npc.isFamily) {
          ctx.persona.mentalHealth = SimContext.clamp(ctx.persona.mentalHealth - 8, 0, 100);
        }
        if (npc.role == NpcRoles.mentor || npc.role == NpcRoles.parent) {
          ctx.persona.influence = SimContext.clamp(ctx.persona.influence - 3, 0, 100);
        }
      }
    }

    final spouse = rel.byRole(NpcRoles.spouse);
    final playerAge = ctx.persona.age(ctx.year);
    if (spouse != null && ctx.rng.chance(0.06) && playerAge < 45) {
      final child = Npc(
        id: ctx.newId('npc'),
        name: _childName(ctx),
        role: NpcRoles.child,
        age: 0,
        loyalty: 70,
        affection: 80,
        power: 5,
        wealth: 0,
      );
      rel.npcs.add(child);
      ctx.emit(EventTypes.childBorn, data: {'npcId': child.id, 'name': child.name});
      ctx.note('${child.name} was born. You missed three votes that week.');
      ctx.persona.mentalHealth = SimContext.clamp(ctx.persona.mentalHealth + 5, 0, 100);
      ctx.persona.cash -= 1500;
    }
  }

  String _childName(SimContext ctx) {
    const names = [
      'Mira', 'Tomas', 'Lea', 'Ash', 'Nadia', 'Emil', 'Ruth', 'Kai', 'Sana', 'Ivo',
      'Alma', 'Nils', 'Zara', 'Pavel', 'Ines', 'Oskar',
    ];
    return ctx.rng.pick(names);
  }

  void _rivalMove(SimContext ctx, Npc npc) {
    final roll = ctx.rng.nextDouble();
    if (roll < 0.45) {
      ctx.persona.fame = SimContext.clamp(ctx.persona.fame - 1, 0, 100);
      ctx.parties.standing = SimContext.clamp(ctx.parties.standing - 2, 0, 100);
      ctx.note('${npc.name} briefed against you in the corridor.', cause: 'rival move');
    } else if (roll < 0.75) {
      ctx.persona.stress = SimContext.clamp(ctx.persona.stress + 6, 0, 100);
      ctx.note('${npc.name} planted a story about your temper.', cause: 'rival move');
      ctx.emit(EventTypes.scandalExposed, data: {'severity': 8, 'title': 'Temper story', 'leak': true});
    } else {
      ctx.media.socialFollowing = (ctx.media.socialFollowing * 0.98).round();
      ctx.note('${npc.name} ran a coordinated pile-on online.');
    }
  }

  void _betrayal(SimContext ctx, Npc npc) {
    npc.role = npc.power > 55 ? NpcRoles.enemy : NpcRoles.rival;
    npc.loyalty = SimContext.clamp(npc.loyalty - 10, 0, 100);
    ctx.emit(EventTypes.relationshipBetrayed, data: {'npcId': npc.id, 'name': npc.name});
    ctx.note('${npc.name} sold you out to the other side.', cause: 'low loyalty');
    ctx.parties.standing = SimContext.clamp(ctx.parties.standing - 4, 0, 100);
  }

  void _offerStoryCard(SimContext ctx) {
    final rel = ctx.relationships;
    final candidates = <String>[];
    final spouse = rel.byRole(NpcRoles.spouse);
    final mentor = rel.byRole(NpcRoles.mentor);
    final rival = rel.byRole(NpcRoles.rival) ?? rel.byRole(NpcRoles.enemy);
    final parent = rel.byRole(NpcRoles.parent);
    if (spouse != null) candidates.add('spouse');
    if (mentor != null) candidates.add('mentor');
    if (rival != null) candidates.add('rival');
    if (parent != null) candidates.add('parent');
    if (candidates.isEmpty) return;

    final id = 'rel_${ctx.tick}';
    switch (ctx.rng.pick(candidates)) {
      case 'spouse':
        final sp = spouse!;
        ctx.offerCard(DecisionCard(
          id: id,
          module: this.id,
          category: 'life',
          title: '${sp.name} wants a word',
          body: 'The kids are asleep and ${sp.name} is sitting at the kitchen table with the '
              'look that means a conversation you cannot leave.',
          expiresTick: ctx.tick + 2,
          options: [
            CardOption(
              id: 'listen',
              label: 'Listen properly',
              hint: 'Marriage improves, a vote is missed.',
              outcome: 'You listened. It cost you a committee meeting and bought you a marriage.',
              deltas: {'rel.${sp.id}.loyalty': 8, 'rel.marriage': -12, 'party.standing': -1},
            ),
            const CardOption(
              id: 'work',
              label: 'There is a vote tonight',
              hint: 'Career first. Tension up.',
              outcome: 'You went to the vote. The kitchen light was off when you got home.',
              deltas: {'party.standing': 3, 'rel.marriage': 12, 'p.mental': -4},
            ),
            CardOption(
              id: 'away',
              label: 'Book a weekend away',
              hint: 'Costs \$900 and saves the mood.',
              outcome: 'Two days by a lake. Nothing political was discussed. It was wonderful.',
              deltas: {'p.cash': -900, 'rel.marriage': -20, 'p.mental': 8, 'p.stress': -10},
              requires: const {'cash': 900},
            ),
          ],
        ));
      case 'mentor':
        final m = mentor!;
        ctx.offerCard(DecisionCard(
          id: id,
          module: this.id,
          category: 'politics',
          title: '${m.name} offers advice',
          body: '"You are rising too fast," ${m.name} says. "Take the safe committee. Let someone '
              'else be the story this month."',
          expiresTick: ctx.tick + 2,
          options: [
            CardOption(
              id: 'take',
              label: 'Take the advice',
              hint: 'Loyalty and party standing up.',
              outcome: 'You kept your head down. ${m.name} noticed.',
              deltas: {'rel.${m.id}.loyalty': 10, 'party.standing': 2, 'p.fame': -1},
            ),
            const CardOption(
              id: 'ignore',
              label: 'Ignore it and lead',
              hint: 'Fame up, mentor loyalty down.',
              outcome: 'You led. Your mentor stopped taking your calls.',
              deltas: {'p.fame': 3, 'legacy.score': 2, 'party.standing': 1},
            ),
          ],
        ));
      case 'rival':
        final r = rival!;
        ctx.offerCard(DecisionCard(
          id: id,
          module: this.id,
          category: 'politics',
          title: '${r.name} is digging',
          body: 'An aide says ${r.name} has been asking staff about your diary and your expenses.',
          expiresTick: ctx.tick + 2,
          options: [
            CardOption(
              id: 'confront',
              label: 'Confront them privately',
              hint: 'Risky. Could reset relations.',
              outcome: 'A short, ugly conversation. They backed off, for now.',
              deltas: {'p.stress': 6, 'rel.${r.id}.loyalty': 6},
            ),
            const CardOption(
              id: 'preempt',
              label: 'Get ahead of the story',
              hint: 'Press relations up, truth stretched.',
              outcome: 'You leaked a gentler version first.',
              deltas: {'media.press': 4, 'p.integrity': -3, 'p.notoriety': 2},
            ),
            CardOption(
              id: 'bribe',
              label: 'Offer them a job to go away',
              hint: 'Costs influence.',
              outcome: 'They took the post. Resentment is cheaper than loyalty.',
              deltas: {'p.influence': -3, 'rel.${r.id}.loyalty': 12, 'patron.cronyism': 3},
              requires: const {'influence': 2},
            ),
          ],
        ));
      case 'parent':
        final par = parent!;
        ctx.offerCard(DecisionCard(
          id: id,
          module: this.id,
          category: 'life',
          title: 'Your ${par.name} called',
          body: '"Are you eating?" Your ${par.name} is ${par.age} and still worries about the '
              'person running a ministry.',
          expiresTick: ctx.tick + 2,
          options: [
            CardOption(
              id: 'visit',
              label: 'Drive over on Sunday',
              hint: 'Family health, some cash cost.',
              outcome: 'Soup, an argument about the news, and a very good nap.',
              deltas: {'rel.${par.id}.affection': 10, 'p.cash': -120, 'p.mental': 6},
            ),
            const CardOption(
              id: 'call',
              label: 'Say you will come next week',
              hint: 'No cost. Nobody believes you.',
              outcome: 'You did not go next week either.',
              deltas: {'p.mental': -2},
            ),
          ],
        ));
    }
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final rel = ctx.relationships;
    switch (event.type) {
      case EventTypes.scandalExposed:
        final severity = event.n('severity').toInt();
        for (final npc in rel.living) {
          if (npc.isFamily) {
            npc.affection = SimContext.clamp(npc.affection - severity ~/ 6, 0, 100);
          } else if (npc.loyalty > 60) {
            npc.loyalty = SimContext.clamp(npc.loyalty - severity ~/ 10, 0, 100);
          }
        }
        if (severity > 35) {
          rel.familyScandal = event.str('title');
        }
      case EventTypes.imprisoned:
        for (final npc in rel.living) {
          if (npc.isHostile) {
            npc.loyalty = SimContext.clamp(npc.loyalty - 20, 0, 100);
          } else if (npc.role != NpcRoles.spouse) {
            npc.loyalty = SimContext.clamp(npc.loyalty - 10, 0, 100);
          }
        }
        rel.marriageTension = SimContext.clamp(rel.marriageTension + 25, 0, 100);
      case EventTypes.releasedFromPrison:
        for (final npc in rel.living) {
          if (!npc.isHostile) npc.loyalty = SimContext.clamp(npc.loyalty + 5, 0, 100);
        }
      case EventTypes.promotionGained:
      case EventTypes.electionWon:
        for (final npc in rel.living) {
          if (!npc.isHostile) {
            npc.loyalty = SimContext.clamp(npc.loyalty + 3, 0, 100);
            npc.affection = SimContext.clamp(npc.affection + 2, 0, 100);
          } else {
            npc.loyalty = SimContext.clamp(npc.loyalty - 4, 0, 100);
          }
        }
      case EventTypes.electionLost:
      case EventTypes.billFailed:
        for (final npc in rel.living) {
          if (npc.isHostile) npc.loyalty = SimContext.clamp(npc.loyalty + 3, 0, 100);
        }
      case EventTypes.death:
        for (final npc in rel.living) {
          if (npc.isFamily) npc.affection = SimContext.clamp(npc.affection - 10, 0, 100);
        }
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    if (action != 'interact') return false;
    final npc = ctx.relationships.byId(args['npcId'] as String?);
    if (npc == null || !npc.alive) return true;
    final kind = args['kind'] as String? ?? 'call';
    npc.lastInteractionTick = ctx.tick;
    switch (kind) {
      case 'call':
        npc.affection = SimContext.clamp(npc.affection + 3, 0, 100);
        npc.loyalty = SimContext.clamp(npc.loyalty + 1, 0, 100);
        ctx.note('You called ${npc.name}.');
        ctx.persona.stress = SimContext.clamp(ctx.persona.stress - 1, 0, 100);
      case 'gift':
        if (ctx.persona.cash < 500) return true;
        ctx.persona.cash -= 500;
        npc.affection = SimContext.clamp(npc.affection + 7, 0, 100);
        npc.loyalty = SimContext.clamp(npc.loyalty + 3, 0, 100);
        ctx.note('You sent ${npc.name} a gift worth \$500.');
      case 'favour':
        if (ctx.persona.influence < 2) return true;
        ctx.persona.influence -= 2;
        npc.loyalty = SimContext.clamp(npc.loyalty + 8, 0, 100);
        ctx.patronage.cronyism = SimContext.clamp(ctx.patronage.cronyism + 2, 0, 100);
        ctx.note('You leaned on a contact for ${npc.name}.', cause: 'patronage');
        ctx.emit(EventTypes.appointed, data: {'npcId': npc.id, 'informal': true});
    }
    return true;
  }
}

class OfficePressure {
  static const int threshold = 4;
}
