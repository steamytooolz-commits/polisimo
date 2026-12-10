import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../../data/activities.dart';

/// The player's own time.
///
/// Activities cost money and weeks of evenings. They can fail. Skill milestones
/// at 25, 50 and 75 grant a perk point, so a long life builds its own shape
/// even if the player never wins an office.
class LifestyleModule extends SimModule {
  @override
  String get id => 'lifestyle';

  @override
  int get order => 16;

  @override
  Set<String> get interests => {EventTypes.heirTookOver};

  @override
  void onTick(SimContext ctx) {}

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    if (action != 'doActivity') return false;
    final def = activityById(args['activityId'] as String? ?? '');
    if (def == null) return true;
    final p = ctx.persona;
    if (p.age(ctx.year) < def.minAge) {
      ctx.note('You are too young for that. Give it a few years.');
      return true;
    }
    if (p.cash < def.cost) {
      ctx.note('That costs \$${def.cost}. You do not have it.');
      return true;
    }
    p.cash -= def.cost;
    final skill = p.skill(def.track);
    final chance = 0.55 + skill / 250 + p.health / 500;
    final success = ctx.rng.chance(chance.clamp(0.15, 0.9));
    final gain = success ? ctx.rng.range(3, 7) : 1;
    p.skills[def.track] = SimContext.clamp(skill + gain, 0, 100);

    switch (def.id) {
      case 'train_baths':
      case 'run_docks':
        p.health = SimContext.clamp(p.health + (success ? 4 : 1), 0, 100);
        ctx.state.life.health = SimContext.clamp(ctx.state.life.health + (success ? 3 : 1), 0, 100);
        p.stress = SimContext.clamp(p.stress - 4, 0, 100);
        ctx.note(success
            ? 'You kept the mornings. The stairs stopped being a problem.'
            : 'You missed two weeks and paid anyway. The body noticed.',
            cause: 'training');
      case 'speaking_class':
        p.charisma = SimContext.clamp(p.charisma + (success ? 3 : 1), 0, 100);
        p.stress = SimContext.clamp(p.stress + 3, 0, 100);
        ctx.note(success
            ? 'You gave a five minute speech without notes. The room listened.'
            : 'You froze in the third week. You went back the next Tuesday.',
            cause: 'practice');
      case 'host_dinner':
        p.fame = SimContext.clamp(p.fame + (success ? 2 : 0), 0, 100);
        p.influence = SimContext.clamp(p.influence + (success ? 1 : 0), 0, 100);
        ctx.note(success
            ? 'The table worked. Two people stayed until one in the morning.'
            : 'One guest left early and the conversation never recovered.',
            cause: 'a room you built');
      case 'read_briefings':
        p.intellect = SimContext.clamp(p.intellect + (success ? 2 : 1), 0, 100);
        ctx.note(success
            ? 'You found the sentence the department had buried on page forty.'
            : 'You read for a month and remembered the footnotes, not the argument.',
            cause: 'reading');
      case 'evening_college':
        p.intellect = SimContext.clamp(p.intellect + (success ? 3 : 1), 0, 100);
        p.skillPoints += success ? 1 : 0;
        ctx.note(success
            ? 'You passed the term and the tutor asked if you had considered a degree.'
            : 'You failed the assessment and kept the reading list.',
            cause: 'a term at college');
      case 'fix_furniture':
        p.cash += success ? ctx.rng.range(700, 1800) : 0;
        ctx.note(success
            ? 'You sold three chairs and a table to a shop in Old Town.'
            : 'The stall was rained off and the tools stayed in the shed.',
            cause: 'work with your hands');
      case 'small_business':
        p.cash += success ? ctx.rng.range(2200, 6000) : -300;
        p.stress = SimContext.clamp(p.stress + (success ? 4 : 9), 0, 100);
        ctx.note(success
            ? 'The lock-up paid for itself in the first year. Barely.'
            : 'The rates came before the customers. You closed in November.',
            cause: 'a business with your name on it');
      case 'walk_wards':
        p.notoriety = SimContext.clamp(p.notoriety + (success ? 1 : 0), 0, 100);
        p.approval = SimContext.clamp(p.approval + (success ? 2 : 0), 0, 100);
        ctx.note(success
            ? 'You learned which stairwell is watched and which door is always open.'
            : 'You got lost in Outer Estates and came home with a cold.',
            cause: 'the streets');
      case 'small_scheme':
        if (success) {
          p.cash += ctx.rng.range(900, 2200);
          p.notoriety = SimContext.clamp(p.notoriety + 2, 0, 100);
          ctx.note('The scheme held for one night. The buyer paid and the van left clean.',
              cause: 'a risk you chose');
        } else {
          ctx.crime.heat = SimContext.clamp(ctx.crime.heat + 10, 0, 100);
          ctx.note('The scheme fell apart at the second corner. Nobody was caught and everybody knew.',
              cause: 'a risk that did not hold');
        }
      case 'parish_volunteer':
        p.mentalHealth = SimContext.clamp(p.mentalHealth + (success ? 3 : 1), 0, 100);
        p.approval = SimContext.clamp(p.approval + (success ? 2 : 0), 0, 100);
        ctx.note(success
            ? 'You stacked tins for a month and learned four names that mattered.'
            : 'The food bank closed early twice. You still went.',
            cause: 'the parish');
      case 'sit_with_dying':
        p.mentalHealth = SimContext.clamp(p.mentalHealth - 4, 0, 100);
        p.integrity = SimContext.clamp(p.integrity + 3, 0, 100);
        ctx.note('You sat with a stranger who had nobody. It was not a story you told at dinner.',
            cause: 'a hard winter');
      case 'campaign_local':
        p.influence = SimContext.clamp(p.influence + (success ? 2 : 0), 0, 100);
        p.approval = SimContext.clamp(p.approval + (success ? 2 : -1), 0, 100);
        ctx.note(success
            ? 'The stall worked. Three people asked you to come back.'
            : 'A man spent ten minutes telling you why every party is the same.',
            cause: 'a street stall');
      default:
        break;
    }

    _milestones(ctx, def.track);
    ctx.emit(EventTypes.skillLearned, data: {
      'id': 'activity_${def.id}',
      'name': def.name,
      'track': def.track,
      'gain': gain,
    });
    ctx.note('${def.name}: ${success ? 'it worked' : 'it did not work'}. ${def.track} is now '
        '${p.skill(def.track)}.', cause: def.costNote);
    return true;
  }

  void _milestones(SimContext ctx, String track) {
    final value = ctx.persona.skill(track);
    for (final threshold in const [25, 50, 75]) {
      final flag = 'milestone_${track}_$threshold';
      if (value < threshold || ctx.state.life.flags.contains(flag)) continue;
      ctx.state.life.flags.add(flag);
      ctx.persona.skillPoints += 1;
      ctx.note('$track reached $threshold. You earned a perk point. Open Perks.',
          cause: 'a skill that grew');
      if (threshold == 75) {
        ctx.unlock('master_$track', 'Mastered $track');
      }
    }
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    if (event.type == EventTypes.heirTookOver) {
      // The new generation keeps the family's skills but starts with one point.
      ctx.persona.skillPoints = 1;
    }
  }
}
