import 'module.dart';
import '../modules/people/people_state.dart';
import '../modules/persona/persona_state.dart';
import 'state/game_state.dart';

/// One data driven effect language shared by decision cards, negotiation
/// outcomes and authored content. Keys are namespaced by module slice so the
/// applier is the only place that knows how to write into other systems.
///
/// Examples:
///   'p.cash': -2000          'p.integrity': 5
///   'party.standing': 4      'media.press': -8
///   'sec.unrest': 6          'econ.unemployment': 2
///   `rel.<npcId>.loyalty`: 5, `faction.reform.loyalty`: -10
class EffectsApplier {
  static int clampInt(int v) => v < 0 ? 0 : (v > 100 ? 100 : v);

  static bool meetsRequirements(GameState state, Map<String, int> requires) {
    for (final entry in requires.entries) {
      if (_value(state, entry.key) < entry.value) return false;
    }
    return true;
  }

  static String unmetReason(GameState state, Map<String, int> requires) {
    for (final entry in requires.entries) {
      final have = _value(state, entry.key);
      if (have < entry.value) {
        return 'Needs ${label(entry.key)} $have/${entry.value}';
      }
    }
    return '';
  }

  static int _value(GameState s, String key) {
    final p = s.persona;
    if (key.startsWith('perk:')) {
      return p.perks.contains(key.substring(5)) ? 1 : 0;
    }
    if (key.startsWith('skill:')) {
      return p.skill(key.substring(6));
    }
    if (key.startsWith('stat:')) {
      return switch (key.substring(5)) {
        'charisma' => p.charisma,
        'intellect' => p.intellect,
        'integrity' => p.integrity,
        'ruthlessness' => p.ruthlessness,
        'health' => p.health,
        'fame' => p.fame,
        _ => 0,
      };
    }
    return switch (key) {
      'cash' => p.cash,
      'fame' => p.fame,
      'approval' => p.approval,
      'influence' => p.influence,
      'officeRank' => p.office.rank,
      _ => 0,
    };
  }

  static void apply(SimContext ctx, Map<String, int> deltas) {
    deltas.forEach((key, value) {
      if (value == 0) return;
      _applyOne(ctx, key, value);
    });
  }

  static void _applyOne(SimContext ctx, String key, int v) {
    final p = ctx.persona;
    final m = ctx.media;
    final c = ctx.corruption;
    final sec = ctx.security;
    final eco = ctx.economy;

    switch (key) {
      case 'p.charisma':
        p.charisma = clampInt(p.charisma + v);
        return;
      case 'p.intellect':
        p.intellect = clampInt(p.intellect + v);
        return;
      case 'p.integrity':
        p.integrity = clampInt(p.integrity + v);
        return;
      case 'p.ruthlessness':
        p.ruthlessness = clampInt(p.ruthlessness + v);
        return;
      case 'p.health':
        p.health = clampInt(p.health + v);
        return;
      case 'p.mental':
        p.mentalHealth = clampInt(p.mentalHealth + v);
        return;
      case 'p.stress':
        p.stress = clampInt(p.stress + v);
        return;
      case 'p.fame':
        p.fame = clampInt(p.fame + v);
        return;
      case 'p.notoriety':
        p.notoriety = clampInt(p.notoriety + v);
        return;
      case 'p.criminal':
        p.criminalRecord = clampInt(p.criminalRecord + v);
        return;
      case 'p.approval':
        p.approval = clampInt(p.approval + v);
        return;
      case 'p.influence':
        p.influence = clampInt(p.influence + v);
        return;
      case 'p.cash':
        p.cash = p.cash + v;
        if (p.cash < 0) p.cash = 0;
        return;
      case 'p.assets':
        p.assets = p.assets + v;
        if (p.assets < 0) p.assets = 0;
        return;
      case 'party.standing':
        ctx.parties.standing = clampInt(ctx.parties.standing + v);
        return;
      case 'party.primary':
        ctx.parties.primarySupport = clampInt(ctx.parties.primarySupport + v);
        return;
      case 'party.discipline':
        ctx.parties.discipline = clampInt(ctx.parties.discipline + v);
        return;
      case 'media.press':
        m.pressRelations = clampInt(m.pressRelations + v);
        return;
      case 'media.social':
        m.socialFollowing = (m.socialFollowing + v * 250).clamp(0, 9999999);
        return;
      case 'media.heat':
        m.scandalHeat = clampInt(m.scandalHeat + v);
        return;
      case 'corr.suspicion':
        c.suspicion = clampInt(c.suspicion + v);
        return;
      case 'corr.slush':
        c.slushFund = c.slushFund + v;
        if (c.slushFund < 0) c.slushFund = 0;
        return;
      case 'sec.unrest':
        sec.unrest = clampInt(sec.unrest + v);
        return;
      case 'sec.safety':
        sec.publicSafety = clampInt(sec.publicSafety + v);
        return;
      case 'sec.terror':
        sec.terrorThreat = clampInt(sec.terrorThreat + v);
        return;
      case 'sec.assassin':
        sec.assassinationRisk = clampInt(sec.assassinationRisk + v);
        return;
      case 'sec.coup':
        sec.coupRisk = clampInt(sec.coupRisk + v);
        return;
      case 'econ.growth':
        eco.growth = (eco.growth + v / 10).clamp(-12.0, 12.0);
        return;
      case 'econ.inflation':
        eco.inflation = (eco.inflation + v / 10).clamp(-5.0, 30.0);
        return;
      case 'econ.unemployment':
        eco.unemployment = (eco.unemployment + v / 10).clamp(1.0, 32.0);
        return;
      case 'econ.debt':
        eco.debt = (eco.debt + v / 10).clamp(0.0, 300.0);
        return;
      case 'econ.tax':
        eco.taxRate = (eco.taxRate + v / 10).clamp(5.0, 75.0);
        return;
      case 'econ.spending':
        eco.spending = (eco.spending + v / 10).clamp(5.0, 75.0);
        return;
      case 'intel.assets':
        ctx.intelligence.assets = (ctx.intelligence.assets + v).clamp(0, 20);
        return;
      case 'intel.exposure':
        ctx.intelligence.exposure = clampInt(ctx.intelligence.exposure + v);
        return;
      case 'patron.cronyism':
        ctx.patronage.cronyism = clampInt(ctx.patronage.cronyism + v);
        return;
      case 'dip.reputation':
        ctx.diplomacy.reputation = clampInt(ctx.diplomacy.reputation + v);
        return;
      case 'legacy.score':
        ctx.legacy.score += v;
        return;
      case 'campaign.momentum':
        ctx.campaign.momentum = clampInt(ctx.campaign.momentum + v);
        return;
      case 'rel.marriage':
        ctx.relationships.marriageTension = clampInt(ctx.relationships.marriageTension + v);
        return;
      case 'life.health':
        ctx.state.life.health = clampInt(ctx.state.life.health + v);
        p.health = clampInt(p.health + v);
        return;
      case 'life.happiness':
        ctx.state.life.happiness = clampInt(ctx.state.life.happiness + v);
        p.mentalHealth = clampInt(p.mentalHealth + v);
        return;
      case 'life.smarts':
        ctx.state.life.smarts = clampInt(ctx.state.life.smarts + v);
        p.intellect = clampInt(p.intellect + v);
        return;
      case 'life.looks':
        ctx.state.life.looks = clampInt(ctx.state.life.looks + v);
        p.charisma = clampInt(p.charisma + v ~/ 2);
        return;
      case 'life.reputation':
        ctx.state.life.reputation = clampInt(ctx.state.life.reputation + v);
        p.approval = clampInt(p.approval + v);
        return;
      case 'life.money':
        p.cash = p.cash + v;
        if (p.cash < 0) p.cash = 0;
        return;
      case 'life.fame':
        p.fame = clampInt(p.fame + v);
        return;
      case 'life.notoriety':
        p.notoriety = clampInt(p.notoriety + v);
        return;
      case 'life.debt':
        ctx.state.life.debt = (ctx.state.life.debt + v).clamp(0, 500000);
        return;
      case 'life.grades':
        ctx.state.life.grades = clampInt(ctx.state.life.grades + v);
        return;
      default:
        break;
    }

    if (key.startsWith('skill:')) {
      final name = key.substring(6);
      p.skills[name] = clampInt(p.skill(name) + v);
      return;
    }
    if (key.startsWith('person.')) {
      _applyPerson(ctx, key, v);
      return;
    }
    if (key.startsWith('rel.')) {
      _applyRelationship(ctx, key, v);
      return;
    }
    if (key.startsWith('faction.')) {
      _applyFaction(ctx, key, v);
    }
  }

  static void _applyPerson(SimContext ctx, String key, int v) {
    final parts = key.split('.');
    if (parts.length != 3) return;
    final person = ctx.people.byId(parts[1]);
    if (person == null || !person.alive) return;
    switch (parts[2]) {
      case 'opinion':
        person.opinion = (person.opinion + v).clamp(-100, 100);
        if (v != 0) {
          person.remember(MemoryEntry(
            year: ctx.year,
            week: ctx.week,
            text: v > 0 ? 'You did something for him.' : 'You did something to him.',
            delta: v,
            kind: 'act',
          ));
        }
      case 'power':
        person.power = clampInt(person.power + v);
      case 'threat':
        person.threat = clampInt(person.threat + v);
      case 'goal':
        person.goalProgress = clampInt(person.goalProgress + v);
    }
  }

  static void _applyRelationship(SimContext ctx, String key, int v) {
    final parts = key.split('.');
    if (parts.length != 3) return;
    final id = parts[1];
    final field = parts[2];
    for (final npc in ctx.relationships.npcs) {
      if (id == 'all' || npc.id == id) {
        if (!npc.alive) continue;
        if (field == 'loyalty') npc.loyalty = clampInt(npc.loyalty + v);
        if (field == 'affection') npc.affection = clampInt(npc.affection + v);
        if (field == 'power') npc.power = clampInt(npc.power + v);
      }
    }
  }

  static void _applyFaction(SimContext ctx, String key, int v) {
    final parts = key.split('.');
    if (parts.length != 3) return;
    final party = ctx.parties.playerParty;
    if (party == null) return;
    for (final faction in party.factions) {
      if (faction.id == parts[1] || parts[1] == 'all') {
        if (parts[2] == 'loyalty') {
          faction.loyalty = clampInt(faction.loyalty + v);
        }
      }
    }
  }

  /// Human readable label used in card hints and effect previews.
  static String label(String key) {
    const staticLabels = {
      'p.charisma': 'Charisma',
      'p.intellect': 'Intellect',
      'p.integrity': 'Integrity',
      'p.ruthlessness': 'Ruthlessness',
      'p.health': 'Health',
      'p.mental': 'Mental health',
      'p.stress': 'Stress',
      'p.fame': 'Fame',
      'p.notoriety': 'Notoriety',
      'p.criminal': 'Criminal record',
      'p.approval': 'Approval',
      'p.influence': 'Influence',
      'p.cash': 'Cash',
      'p.assets': 'Assets',
      'party.standing': 'Party standing',
      'party.primary': 'Primary support',
      'party.discipline': 'Party discipline',
      'media.press': 'Press relations',
      'media.social': 'Social reach',
      'media.heat': 'Scandal heat',
      'corr.suspicion': 'Suspicion',
      'corr.slush': 'Slush fund',
      'sec.unrest': 'Unrest',
      'sec.safety': 'Public safety',
      'sec.terror': 'Terror threat',
      'sec.assassin': 'Assassination risk',
      'sec.coup': 'Coup risk',
      'econ.growth': 'Growth',
      'econ.inflation': 'Inflation',
      'econ.unemployment': 'Unemployment',
      'econ.debt': 'Debt',
      'econ.tax': 'Tax rate',
      'econ.spending': 'Spending',
      'intel.assets': 'Intelligence assets',
      'intel.exposure': 'Intel exposure',
      'patron.cronyism': 'Cronyism',
      'dip.reputation': 'World standing',
      'legacy.score': 'Legacy',
      'rel.marriage': 'Marriage tension',
      'life.health': 'Health',
      'life.happiness': 'Happiness',
      'life.smarts': 'Smarts',
      'life.looks': 'Looks',
      'life.reputation': 'Reputation',
      'life.money': 'Money',
      'life.fame': 'Fame',
      'life.notoriety': 'Notoriety',
      'life.debt': 'Debt',
      'life.grades': 'Grades',
      'cash': 'Cash',
      'fame': 'Fame',
      'approval': 'Approval',
      'influence': 'Influence',
      'officeRank': 'Office seniority',
      'campaign.momentum': 'Campaign momentum',
    };
    final direct = staticLabels[key];
    if (direct != null) return direct;
    if (key.startsWith('stat:')) {
      final name = key.substring(5);
      return name[0].toUpperCase() + name.substring(1);
    }
    if (key.startsWith('rel.')) {
      final parts = key.split('.');
      if (parts.length == 3) return '${parts[2]} (${parts[1]})';
    }
    if (key.startsWith('faction.')) {
      final parts = key.split('.');
      if (parts.length == 3) return '${parts[1]} loyalty';
    }
    return key;
  }
}
