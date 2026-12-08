/// A perk the player can buy with a skill point.
///
/// Perks change which decision cards appear and how the world reacts, so two
/// careers with the same seed can diverge on choices alone.
class PerkDef {
  final String id;
  final String name;
  final String description;

  /// What the perk does mechanically, in plain words.
  final String effect;
  final String branch;
  final Map<String, int> deltas;
  final List<String> requires;

  const PerkDef({
    required this.id,
    required this.name,
    required this.description,
    required this.effect,
    required this.branch,
    this.deltas = const {},
    this.requires = const [],
  });
}

const List<PerkDef> perks = [
  PerkDef(
    id: 'orator',
    name: 'Orator',
    description: 'You can hold a room without notes.',
    effect: '+6 charisma, +8 oratory skill. Debate cards appear more often.',
    branch: 'Voice',
    deltas: {'p.charisma': 6, 'skill:oratory': 8},
  ),
  PerkDef(
    id: 'fixer',
    name: 'Fixer',
    description: 'You know who to call, and what it costs.',
    effect: '+8 deal-making, +4 influence. More patronage cards.',
    branch: 'Machine',
    deltas: {'skill:dealMaking': 8, 'p.influence': 4},
  ),
  PerkDef(
    id: 'clean',
    name: 'Clean hands',
    description: 'Your record is boring, which is a kind of armour.',
    effect: '+8 integrity. Scandals cost you less approval.',
    branch: 'Record',
    deltas: {'p.integrity': 8},
  ),
  PerkDef(
    id: 'attack_dog',
    name: 'Attack dog',
    description: 'You are the person they send out to say the unsayable.',
    effect: '+8 ruthlessness, +4 fame. Negative campaign options are stronger.',
    branch: 'Voice',
    deltas: {'p.ruthlessness': 8, 'p.fame': 4},
    requires: ['orator'],
  ),
  PerkDef(
    id: 'constituency',
    name: 'Constituency first',
    description: 'You know every street in the ward by name.',
    effect: '+10 approval, +6 local approval. Casework cards appear more often.',
    branch: 'Record',
    deltas: {'p.approval': 10},
  ),
  PerkDef(
    id: 'media_savvy',
    name: 'Media savvy',
    description: 'You can turn a hostile interview into a clip they share.',
    effect: '+8 press relations, +2 fame. Press cards appear more often.',
    branch: 'Voice',
    deltas: {'media.press': 8, 'p.fame': 2},
  ),
  PerkDef(
    id: 'numbers',
    name: 'Numbers man',
    description: 'You read the spreadsheets nobody else opens.',
    effect: '+8 intellect. Department targets are easier to hit.',
    branch: 'Mind',
    deltas: {'p.intellect': 8},
  ),
  PerkDef(
    id: 'machine',
    name: 'Machine politics',
    description: 'The organisers take your calls before the leader does.',
    effect: '+10 party standing, +6 discipline. Leadership ballots easier.',
    branch: 'Machine',
    deltas: {'party.standing': 10, 'party.discipline': 6},
    requires: ['fixer'],
  ),
  PerkDef(
    id: 'iron_constitution',
    name: 'Iron constitution',
    description: 'You have not been ill since 1998.',
    effect: '+10 health, +6 mental health.',
    branch: 'Mind',
    deltas: {'p.health': 10, 'p.mental': 6},
  ),
  PerkDef(
    id: 'safe_pair',
    name: 'Safe pair of hands',
    description: 'The party trusts you with the awkward brief.',
    effect: '+6 standing, +10 integrity. Ministerial blame is lower.',
    branch: 'Record',
    deltas: {'party.standing': 6, 'p.integrity': 10},
    requires: ['clean'],
  ),
];

PerkDef? perkById(String id) {
  for (final perk in perks) {
    if (perk.id == id) return perk;
  }
  return null;
}
