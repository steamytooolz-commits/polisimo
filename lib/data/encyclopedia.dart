/// In-game encyclopedia. One entry per system, written in plain language so the
/// player can understand what the simulation is doing to them.
class EncyclopediaEntry {
  final String title;
  final String module;
  final String body;

  const EncyclopediaEntry(this.title, this.module, this.body);
}

const List<EncyclopediaEntry> encyclopedia = [
  EncyclopediaEntry(
    'Time and the calendar',
    'calendar',
    'The simulation advances one week per tap. A year has 52 weeks. General elections fall in '
        'weeks 33-41 of every fourth year; council elections fall in year 2 of the cycle. '
        'Week 12 is budget week. Your age, health and term all move on this clock.',
  ),
  EncyclopediaEntry(
    'Persona: body, mind, money',
    'persona',
    'Charisma, intellect, integrity and ruthlessness are your raw materials. Health and mental '
        'health decay with stress and age; stress rises with the office you hold. Cash comes from '
        'salary and falls with lifestyle costs and family. Influence is political capital, spent on '
        'favours, appointments and pressure.',
  ),
  EncyclopediaEntry(
    'Relationships and loyalty',
    'relationships',
    'Family, mentors, rivals and enemies each carry loyalty and affection from 0-100. Ignoring '
        'people erodes both. Low loyalty plus real power produces betrayal. NPCs age and die '
        'whether or not you are watching, and a family scandal can follow you into an election.',
  ),
  EncyclopediaEntry(
    'Parties, factions and whips',
    'parties',
    'Every party is a five-dimensional policy vector (economy, social, authority, environment, '
        'nationalism) plus factions offset from it. Your ideological distance from your party '
        'drives faction loyalty and your standing inside it. Factions whose loyalty collapses '
        'split and take seats with them.',
  ),
  EncyclopediaEntry(
    'Elections',
    'elections',
    'A constituency result combines your approval, fame, charisma and oratory, your campaign '
        'momentum and spending, the national swing, incumbency, gerrymandering, turnout and the '
        'weather on the day. National seat totals come from the same shares applied seat by seat.',
  ),
  EncyclopediaEntry(
    'Legislature',
    'legislature',
    'Bills carry clauses, an ideology load and policy effects. Support is sum of party seats '
        'weighted by ideological affinity, plus influence spent whipping. Passing a bill moves the '
        'economy, the press, faction loyalty and your legacy. Budget week forces a finance act.',
  ),
  EncyclopediaEntry(
    'Economy',
    'economy',
    'Growth reacts to unemployment, tax, spending and shocks. Unemployment follows growth. '
        'Inflation follows spending minus tax and growth. Debt accumulates with the deficit and '
        'interest. The misery index feeds public mood, which feeds elections and unrest.',
  ),
  EncyclopediaEntry(
    'Media and scandal',
    'media',
    'Press relations, scandals and the economy set your approval. Scandal risk rises with your '
        'criminal record, bribes taken, cronyism and notoriety. Investigative desks publish on '
        'their own schedule; a denial can help or make it worse.',
  ),
  EncyclopediaEntry(
    'Corruption and the law',
    'corruption',
    'Every envelope is written down. Suspicion rises with criminal record and ledger size, and '
        'prosecutors open a case when heat is high. Evidence accumulates through probe and charge, '
        'then a trial compares evidence against your defence: charisma, influence, lawyers, assets.',
  ),
  EncyclopediaEntry(
    'Security and crisis',
    'security',
    'Unrest is driven by unemployment, inflation, recession, austerity and scandal pressure. High '
        'unrest spawns protests, strikes and riots. Terror threat rises with war. Assassination risk '
        'scales with fame, notoriety, unrest and office. Coup risk needs a president, a hostile '
        'street and a lukewarm officer corps.',
  ),
  EncyclopediaEntry(
    'Diplomacy',
    'diplomacy',
    'Four neighbours and one domestic institution track relations from -100 to 100. '
        'Sanctions follow collapsed relations, war follows worse. Trade and reputation feed the '
        'economy and your standing at home.',
  ),
  EncyclopediaEntry(
    'Intelligence',
    'intelligence',
    'Assets produce files: scandal, secrets and leverage. Using a file buys influence and costs '
        'exposure. Counter-intelligence sweeps reduce exposure. Leaks can come from your own side.',
  ),
  EncyclopediaEntry(
    'Patronage and appointments',
    'patronage',
    'Once you hold a mayoralty or a ministry you can fill posts. Loyalists are safe and '
        'incompetent; technocrats deliver and owe you nothing. Cronyism accumulates until a paper '
        'finds the list, then the media and prosecutors take an interest.',
  ),
  EncyclopediaEntry(
    'Legacy',
    'legacy',
    'Score combines bills, elections, years in office, approval, fame, reputation, assets, minus '
        'criminal record, scandals and ledgers. At death or retirement the history book is written '
        'and achievements are locked in.',
  ),
];

class AchievementDef {
  final String id;
  final String name;
  final String description;

  const AchievementDef(this.id, this.name, this.description);
}

const List<AchievementDef> achievements = [
  AchievementDef('first_bill', 'First bill', 'Passed your first bill.'),
  AchievementDef('councillor', 'Ward level', 'Won your first elected office.'),
  AchievementDef('mp', 'Westminster bound', 'Entered parliament.'),
  AchievementDef('president', 'Head of government', 'Reached the top of the ladder.'),
  AchievementDef('leader', 'Party leader', 'Led a party through a ballot.'),
  AchievementDef('criminal', 'On file', 'Built a criminal record of 30 or more.'),
  AchievementDef('jailbird', 'Served time', 'Spent time in prison.'),
  AchievementDef('survivor', 'Survivor', 'Survived an assassination attempt.'),
  AchievementDef('sugar_daddy', 'Sugar daddy', 'Took five envelopes.'),
  AchievementDef('kingmaker', 'Kingmaker', 'Used intelligence to swing three decisions.'),
  AchievementDef('veteran', 'Veteran', 'Fought five elections.'),
  AchievementDef('famous', 'Household name', 'Reached fame 85.'),
  AchievementDef('rich', 'Comfortable', 'Assets of a million.'),
];
