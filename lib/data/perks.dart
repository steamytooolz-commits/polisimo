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

  // The six life tracks. A point comes at skill 25, 50 and 75, so a long life
  // earns its own build instead of waiting for a promotion.
  PerkDef(
    id: 'body_fit',
    name: 'Working body',
    description: 'You can take a stairwell without stopping.',
    effect: '+8 fitness, +4 health. Hard weeks cost less health.',
    branch: 'Body',
    deltas: {'skill:fitness': 8, 'p.health': 4},
  ),
  PerkDef(
    id: 'body_iron',
    name: 'Iron habit',
    description: 'Training is no longer a decision. It is a day of the week.',
    effect: '+8 health, +6 fitness. Illness arrives later.',
    branch: 'Body',
    deltas: {'p.health': 8, 'skill:fitness': 6},
    requires: ['body_fit'],
  ),
  PerkDef(
    id: 'body_relentless',
    name: 'Relentless',
    description: 'You recover from a bad month faster than other people.',
    effect: '+10 fitness, +6 mental health. Long campaigns hurt less.',
    branch: 'Body',
    deltas: {'skill:fitness': 10, 'p.mental': 6},
    requires: ['body_iron'],
  ),
  PerkDef(
    id: 'charm_school',
    name: 'Room reader',
    description: 'You know who is about to speak before they do.',
    effect: '+8 charm, +4 charisma. Court and social activities improve.',
    branch: 'Voice',
    deltas: {'skill:charm': 8, 'p.charisma': 4},
  ),
  PerkDef(
    id: 'charm_host',
    name: 'The host',
    description: 'People remember your table, not your speech.',
    effect: '+6 charm, +4 fame. Invitations turn into networks.',
    branch: 'Voice',
    deltas: {'skill:charm': 6, 'p.fame': 4},
    requires: ['charm_school'],
  ),
  PerkDef(
    id: 'charm_kingmaker',
    name: 'Kingmaker',
    description: 'You can put someone in a room and take them out again.',
    effect: '+8 influence, +6 charm. Challenges and deals land better.',
    branch: 'Voice',
    deltas: {'p.influence': 8, 'skill:charm': 6},
    requires: ['charm_host'],
  ),
  PerkDef(
    id: 'mind_reader',
    name: 'Deep reader',
    description: 'You read the file nobody else opened.',
    effect: '+8 intellect. Briefings and research pay more.',
    branch: 'Mind',
    deltas: {'skill:intellect': 8, 'p.intellect': 4},
  ),
  PerkDef(
    id: 'mind_analyst',
    name: 'Analyst',
    description: 'Numbers stop being a language and become a tool.',
    effect: '+8 intellect, +6 finance. Investments fail less often.',
    branch: 'Mind',
    deltas: {'skill:intellect': 8, 'skill:craft': 6},
    requires: ['mind_reader'],
  ),
  PerkDef(
    id: 'mind_strategist',
    name: 'Strategist',
    description: 'You see the next three moves, including the one against you.',
    effect: '+6 influence, +6 intellect. Plots are easier to uncover.',
    branch: 'Mind',
    deltas: {'p.influence': 6, 'skill:intellect': 6},
    requires: ['mind_analyst'],
  ),
  PerkDef(
    id: 'hands_maker',
    name: 'Maker',
    description: 'You can fix a thing and sell the fix.',
    effect: '+8 craft. Side work and small business pay more.',
    branch: 'Hands',
    deltas: {'skill:craft': 8},
  ),
  PerkDef(
    id: 'hands_operator',
    name: 'Operator',
    description: 'You run the paperwork like a second business.',
    effect: '+6 craft, +6 finance. Investment losses are smaller.',
    branch: 'Hands',
    deltas: {'skill:craft': 6, 'skill:intellect': 4},
    requires: ['hands_maker'],
  ),
  PerkDef(
    id: 'hands_empire',
    name: 'Small empire',
    description: 'Three rooms, two vans and a name on a door.',
    effect: '+8 craft, +6 influence. Business activities can grow.',
    branch: 'Hands',
    deltas: {'skill:craft': 8, 'p.influence': 6},
    requires: ['hands_operator'],
  ),
  PerkDef(
    id: 'street_smart',
    name: 'Street smart',
    description: 'You know which door is watched and which is not.',
    effect: '+8 street. Crime preparation is safer.',
    branch: 'Street',
    deltas: {'skill:street': 8},
  ),
  PerkDef(
    id: 'street_connected',
    name: 'Connected',
    description: 'Someone owes you in every district.',
    effect: '+6 street, +4 notoriety. Crews cost less and talk more.',
    branch: 'Street',
    deltas: {'skill:street': 6, 'p.notoriety': 4},
    requires: ['street_smart'],
  ),
  PerkDef(
    id: 'street_ghost',
    name: 'Ghost',
    description: 'The police have a file. The file has no photograph.',
    effect: '+8 street, +6 ruthlessness. Cases build more slowly.',
    branch: 'Street',
    deltas: {'skill:street': 8, 'p.ruthlessness': 6},
    requires: ['street_connected'],
  ),
  PerkDef(
    id: 'faith_believer',
    name: 'Believer',
    description: 'You still know the words, and they still work.',
    effect: '+8 faith, +4 mental health. Grief costs less.',
    branch: 'Faith',
    deltas: {'skill:faith': 8, 'p.mental': 4},
  ),
  PerkDef(
    id: 'faith_confessor',
    name: 'Confessor',
    description: 'People tell you things they have not told themselves.',
    effect: '+6 faith, +6 integrity. Confessions and secrets land better.',
    branch: 'Faith',
    deltas: {'skill:faith': 6, 'p.integrity': 6},
    requires: ['faith_believer'],
  ),
  PerkDef(
    id: 'faith_martyr',
    name: 'Martyr',
    description: 'You will pay for this, and you have decided it is worth it.',
    effect: '+10 faith, +4 approval. Public sacrifice is remembered.',
    branch: 'Faith',
    deltas: {'skill:faith': 10, 'p.approval': 4},
    requires: ['faith_confessor'],
  ),
];

PerkDef? perkById(String id) {
  for (final perk in perks) {
    if (perk.id == id) return perk;
  }
  return null;
}
