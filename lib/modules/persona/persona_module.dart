import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import '../../data/perks.dart';
import 'persona_state.dart';

/// Body, wallet, reputation and the career ladder.
///
/// Reacts to promotions, convictions and health shocks rather than reaching
/// into other modules, so the ladder is always advanced by events.
class PersonaModule extends SimModule {
  @override
  String get id => 'persona';

  @override
  int get order => 10;

  @override
  Set<String> get interests => {
        EventTypes.promotionGained,
        EventTypes.demoted,
        EventTypes.fired,
        EventTypes.resigned,
        EventTypes.imprisoned,
        EventTypes.releasedFromPrison,
        EventTypes.trialVerdict,
        EventTypes.healthCrisis,
        EventTypes.death,
        EventTypes.relationshipBetrayed,
        EventTypes.campaignStarted,
        EventTypes.yearEnded,
      };

  @override
  void onTick(SimContext ctx) {
    final p = ctx.persona;
    if (!p.alive) return;
    final age = p.age(ctx.year);

    _money(ctx, age);
    if (ctx.week % 4 == 0) _bodyAndMind(ctx, age);
    _mortality(ctx, age);
    _offerLifeCard(ctx, age);

    if (p.cash <= 0 && ctx.rng.chance(0.08)) {
      ctx.emit(EventTypes.broke, data: {'cash': p.cash});
      ctx.note('You are broke. The rent does not care about your polling numbers.');
      p.mentalHealth = SimContext.clamp(p.mentalHealth - 4, 0, 100);
    }
  }

  void _money(SimContext ctx, int age) {
    final p = ctx.persona;
    if (p.inPrison) {
      p.cash -= 40;
      return;
    }
    final salary = p.retired ? (p.office.annualSalary * 0.35 / 52).round() : p.weeklySalary();
    p.cash += salary;
    final dependents = ctx.relationships.family.length;
    final lifestyle = ((p.office.rank * 900) + 14000 + dependents * 3800) / 52;
    p.cash -= lifestyle.round();
    // Assets pay a small return; property and shares make scandals survivable.
    if (p.assets > 0) {
      p.cash += (p.assets * 0.035 / 52).round();
    }
    if (!p.retired && age >= 68 && p.office.rank < Office.minister.rank) {
      p.retired = true;
      ctx.note('You quietly stopped standing for things.');
    }
  }

  void _bodyAndMind(SimContext ctx, int age) {
    final p = ctx.persona;
    final pressure = p.office.rank;
    final ageDrag = age > 50 ? (age - 50) ~/ 8 : 0;

    // The body only really suffers once the job is relentless and the stress
    // is chronic. Ordinary weeks recover.
    var healthDelta = 1;
    if (pressure >= 4) healthDelta -= 1;
    if (p.stress > 65) healthDelta -= 1;
    if (p.health < 40) healthDelta -= 1;
    healthDelta -= ageDrag;
    p.health = SimContext.clamp(p.health + healthDelta, 0, 100);
    p.stress = SimContext.clamp(
      p.stress + ctx.rng.range(0, 1) + pressure ~/ 2 - 1,
      0,
      100,
    );

    final target = 55 +
        (p.approval > 55 ? 8 : -6) +
        (p.office.rank > 4 ? -8 : 0) +
        (p.cash < 3000 ? -10 : 0);
    final mentalDelta = (target - p.mentalHealth) > 0 ? 1 : -1;
    p.mentalHealth = SimContext.clamp(p.mentalHealth + mentalDelta, 0, 100);

    if (p.health < 25 && ctx.rng.chance(0.2)) {
      ctx.emit(EventTypes.healthCrisis, data: {'health': p.health}, because: 'exhaustion');
      ctx.note('Your body filed a complaint. You collapsed in a corridor.');
    }
    if (p.vitality < 20 && ctx.rng.chance(0.25)) {
      p.cash -= 1200;
      ctx.note('A private clinic bill arrived: \u0024${1200}.');
    }
  }

  void _mortality(SimContext ctx, int age) {
    final p = ctx.persona;
    if (p.health <= 0) {
      ctx.emit(EventTypes.death, data: {'cause': 'ill health', 'age': age});
      ctx.note('Your health gave out at $age.');
      return;
    }
    final base = age < 50 ? 0.00008 : (age < 65 ? 0.0006 : (age < 78 ? 0.002 : 0.008));
    final risk = base * (1 + (100 - p.health) / 60) * (p.stress > 80 ? 1.4 : 1.0);
    if (ctx.rng.chance(risk)) {
      ctx.emit(EventTypes.death, data: {'cause': 'natural causes', 'age': age});
      ctx.note('You died at $age. The papers were kind for a week.');
    }
  }

  void _offerLifeCard(SimContext ctx, int age) {
    if (ctx.week % 3 != 0) return;
    final p = ctx.persona;
    final id = 'life_${ctx.tick}_${ctx.week}';
    if (p.skillPoints > 0 && ctx.week % 9 == 0) {
      ctx.note('You have ${p.skillPoints} skill point(s) to spend. Open Perks.');
    }

    if (p.stress > 55 || p.health < 45) {
      ctx.offerCard(DecisionCard(
        id: id,
        module: id,
        category: 'life',
        title: 'Running on fumes',
        body: 'You have not slept properly in three weeks. Your hands shake before questions '
            'in the House. Something has to give.',
        expiresTick: ctx.tick + 2,
        options: [
          const CardOption(
            id: 'rest',
            label: 'Take a week off',
            hint: 'Health and mind recover, momentum slips.',
            outcome: 'You slept. The world kept spinning without you, which stung.',
            deltas: {'p.health': 5, 'p.mental': 8, 'p.stress': -18, 'p.fame': -1},
          ),
          const CardOption(
            id: 'push',
            label: 'Push through',
            hint: 'Fame rises, health and mind suffer.',
            outcome: 'You pushed through on coffee and spite.',
            deltas: {'p.fame': 2, 'p.health': -6, 'p.mental': -5, 'p.stress': 10},
          ),
          CardOption(
            id: 'doctor',
            label: 'See a private doctor',
            hint: 'Costs \$1,400.',
            outcome: 'A very discreet doctor prescribed rest you did not take.',
            deltas: {'p.cash': -1400, 'p.health': 8, 'p.mental': 3},
            requires: const {'cash': 1400},
          ),
        ],
      ));
      return;
    }

    final cards = <DecisionCard>[
      DecisionCard(
        id: id,
        module: id,
        category: 'life',
        title: 'A free evening',
        body: 'Nothing in the diary. A rare and slightly terrifying void.',
        expiresTick: ctx.tick + 2,
        options: [
          const CardOption(
            id: 'study',
            label: 'Read the briefing books',
            hint: 'Intellect up, mind down.',
            outcome: 'You understood the bill better than its author.',
            deltas: {'p.intellect': 1, 'p.mental': -2, 'p.stress': 3},
          ),
          const CardOption(
            id: 'gym',
            label: 'Train',
            hint: 'Health up.',
            outcome: 'You ran five kilometres and hated every one.',
            deltas: {'p.health': 3, 'p.stress': -4},
          ),
          const CardOption(
            id: 'network',
            label: 'Work the room at a party dinner',
            hint: 'Party standing and fame up.',
            outcome: 'You shook forty hands and remembered twelve names.',
            deltas: {'party.standing': 2, 'p.fame': 1, 'p.stress': 4},
          ),
        ],
      ),
      DecisionCard(
        id: id,
        module: id,
        category: 'life',
        title: 'The personal brand',
        body: 'A consultant says your image is "a bit civil servant". They want \$1,800 to fix it.',
        expiresTick: ctx.tick + 2,
        options: [
          CardOption(
            id: 'pay',
            label: 'Hire the consultant',
            hint: 'Spend \$1,800 for charisma and reach.',
            outcome: 'New suits, better answers. It worked.',
            deltas: {'p.cash': -1800, 'p.charisma': 2, 'p.fame': 2},
            requires: const {'cash': 1800},
          ),
          const CardOption(
            id: 'skip',
            label: 'Decline',
            hint: 'Save the money, stay yourself.',
            outcome: 'You stayed yourself. The consultant billed for the meeting.',
            deltas: {'p.cash': -200},
          ),
        ],
      ),
    ];
    final chosen = ctx.rng.chance(0.35 + (age > 50 ? 0.2 : 0)) ? cards[1] : cards[0];
    ctx.offerCard(chosen);
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    if (action != 'learnPerk') return false;
    final perk = perkById(args['perkId'] as String? ?? '');
    if (perk == null) return true;
    final p = ctx.persona;
    if (p.perks.contains(perk.id)) return true;
    if (p.skillPoints <= 0) {
      ctx.note('You have no skill points. Win something first.');
      return true;
    }
    for (final required in perk.requires) {
      if (!p.perks.contains(required)) {
        ctx.note('That perk needs another one first.');
        return true;
      }
    }
    p.skillPoints -= 1;
    p.perks.add(perk.id);
    perk.deltas.forEach((key, value) {
      switch (key) {
        case 'p.charisma':
          p.charisma = SimContext.clamp(p.charisma + value, 0, 100);
        case 'p.intellect':
          p.intellect = SimContext.clamp(p.intellect + value, 0, 100);
        case 'p.integrity':
          p.integrity = SimContext.clamp(p.integrity + value, 0, 100);
        case 'p.ruthlessness':
          p.ruthlessness = SimContext.clamp(p.ruthlessness + value, 0, 100);
        case 'p.health':
          p.health = SimContext.clamp(p.health + value, 0, 100);
        case 'p.mental':
          p.mentalHealth = SimContext.clamp(p.mentalHealth + value, 0, 100);
        case 'p.approval':
          p.approval = SimContext.clamp(p.approval + value, 0, 100);
        case 'p.fame':
          p.fame = SimContext.clamp(p.fame + value, 0, 100);
        case 'p.influence':
          p.influence = SimContext.clamp(p.influence + value, 0, 100);
        case 'party.standing':
          ctx.parties.standing = SimContext.clamp(ctx.parties.standing + value, 0, 100);
        case 'party.discipline':
          ctx.parties.discipline = SimContext.clamp(ctx.parties.discipline + value, 0, 100);
        case 'media.press':
          ctx.media.pressRelations = SimContext.clamp(ctx.media.pressRelations + value, 0, 100);
        default:
          if (key.startsWith('skill:')) {
            final name = key.substring(6);
            p.skills[name] = SimContext.clamp(p.skill(name) + value, 0, 100);
          }
      }
    });
    ctx.emit(EventTypes.skillLearned, data: {'id': perk.id, 'name': perk.name});
    ctx.unlock('perk_${perk.id}', 'Took the ${perk.name} perk');
    ctx.note('You trained: ${perk.name}. ${perk.effect}');
    return true;
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final p = ctx.persona;
    switch (event.type) {
      case EventTypes.promotionGained:
        final target = Office.values.firstWhere(
          (o) => o.name == event.str('to'),
          orElse: () => p.office,
        );
        if (target.rank > p.office.rank) {
          p.office = target;
          p.officeSinceYear = ctx.year;
          p.influence = SimContext.clamp(p.influence + 6, 0, 100);
          p.fame = SimContext.clamp(p.fame + 8, 0, 100);
          p.skillPoints += 1;
          ctx.note('You are now ${target.title}.', cause: event.because);
        }
      case EventTypes.demoted:
        final next = Office.values[(p.office.index - 1).clamp(0, Office.values.length - 1)];
        p.office = next;
        p.mentalHealth = SimContext.clamp(p.mentalHealth - 6, 0, 100);
        ctx.note('You were moved down to ${next.title}.', cause: event.because);
      case EventTypes.fired:
      case EventTypes.resigned:
        if (p.office.rank > Office.partyWorker.rank) {
          ctx.note('You lost your post: ${p.office.title}.', cause: event.because);
        }
        p.office = Office.partyWorker;
        p.termEndsYear = 0;
      case EventTypes.imprisoned:
        p.inPrison = true;
        p.office = Office.citizen;
        p.criminalRecord = SimContext.clamp(p.criminalRecord + 30, 0, 100);
        p.fame = SimContext.clamp(p.fame + 5, 0, 100);
        p.mentalHealth = SimContext.clamp(p.mentalHealth - 25, 0, 100);
        p.prisonReleaseWeek = ctx.tick + ((event.n('weeks') > 0 ? event.n('weeks') : 52).toInt());
        ctx.note('You were taken down. The cell has a view of a wall.', cause: event.because);
      case EventTypes.releasedFromPrison:
        p.inPrison = false;
        p.mentalHealth = SimContext.clamp(p.mentalHealth + 10, 0, 100);
        ctx.note('Released. Nobody was waiting at the gate.');
      case EventTypes.healthCrisis:
        p.health = SimContext.clamp(p.health - 8, 0, 100);
        p.stress = SimContext.clamp(p.stress + 15, 0, 100);
      case EventTypes.relationshipBetrayed:
        p.mentalHealth = SimContext.clamp(p.mentalHealth - 8, 0, 100);
        p.trustHit();
      case EventTypes.death:
        p.alive = false;
      case EventTypes.campaignStarted:
        p.stress = SimContext.clamp(p.stress + 10, 0, 100);
      case EventTypes.yearEnded:
        p.influence = SimContext.clamp(p.influence + 1, 0, 100);
    }
  }

}

extension on PersonaState {
  void trustHit() {
    notoriety = SimContext.clamp(notoriety + 2, 0, 100);
  }
}
