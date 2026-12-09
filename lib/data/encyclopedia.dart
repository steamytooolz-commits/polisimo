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
    'People with lives',
    'people',
    'Twelve named public figures are alive at the start and between twelve and twenty at any '
        'time. Each carries an identity, an ambition, a secret, a memory and an opinion of you '
        'from -100 to +100. Their opinion is the sum of real memories: a bill you killed, a job '
        'you handed out, a favour, a betrayal, a piece of gossip. They pursue a goal every four '
        'weeks, so they can be promoted, ruined, married, widowed or dead without your help. '
        'Gossip moves through their bonds, so reputation reaches the press before the press '
        'reaches you.',
  ),
  EncyclopediaEntry(
    'Campaigns and wards',
    'campaign',
    'A campaign runs for five or six weeks. Each week the poll moves with momentum, events and '
        'noise, and the margin of error shrinks with ground game and endorsements. On polling day '
        'every ward is counted separately: baseline lean, national swing, incumbency, ground '
        'spend, endorsements, negativity, turnout and weather. The result screen shows the reason '
        'for each ward. A campaign you lose can cost you the office you were defending.',
  ),
  EncyclopediaEntry(
    'Offices and the ladder',
    'offices',
    'Each office is a different job. A mayor allocates a city budget and watches roads, housing, '
        'safety and parks decay or recover. An MP clears a casework queue and does local favours. '
        'A minister pushes a department target while blame accumulates. A leader manages factions, '
        'whips and a spill risk. A president runs a cabinet and live crises. Requirements are '
        'checked before you can enter each race, and losing can drop you back down a rung.',
  ),
  EncyclopediaEntry(
    'The press archive',
    'press',
    'Every few weeks a headline about you is written into a permanent archive, kept by year and '
        'taggable by career, scandal or life. Scandals build through four named stages over eight '
        'weeks and then pay off: your integrity, influence and press relations decide whether the '
        'story clears you or leaves a mark. When the run ends the archive is used to write your '
        'obituary and a memoir by the person who liked you least.',
  ),
  EncyclopediaEntry(
    'Perks',
    'persona',
    'Promotions give skill points. A perk is permanent: it raises a stat, unlocks a branch, or '
        'changes which authored dilemmas appear. Orator, Fixer, Clean hands, Attack dog, '
        'Constituency first, Media savvy, Numbers man, Machine politics, Iron constitution and '
        'Safe pair of hands. Two careers on the same seed diverge on perks alone.',
  ),
  EncyclopediaEntry(
    'Life from birth',
    'life',
    'A new game can start at birth. One tap is one year: the body ages, money moves, family '
        'changes and one authored event asks a question. Health, happiness, smarts, looks and '
        'reputation move with your choices. School, work, love, children, debt and old age are '
        'all simulated. Politics is one career inside the life and starts only when you join a '
        'party, at 18 or later. A life can end in debt, prison, illness or old age.',
  ),
  EncyclopediaEntry(
    'The living map',
    'map',
    'Five regions hold twelve wards. Each ward has a holder, a margin, a population and a '
        'history. Campaigns and elections change the holder; every change records the year and '
        'the reason. Regions age slowly: population and median age move every year, and some '
        'wards drift to another party without an election.',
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
  AchievementDef('byline', 'In the record', 'Collected 25 headlines in the press archive.'),
  AchievementDef('campaigner', 'On the stump', 'Won a multi-week campaign ward by ward.'),
  AchievementDef('coalition', 'Kingmaker', 'Formed a coalition after a hung parliament.'),
  AchievementDef('mayor', 'City hall', 'Became mayor.'),
  AchievementDef('minister', 'Department', 'Became a minister.'),
  AchievementDef('memoir', 'Written by an enemy', 'Reached the end of a career that earned a memoir.'),
  AchievementDef('gossip', 'The talk of the town', 'Was the subject of 10 pieces of gossip.'),
  AchievementDef('school_leaver', 'School leaver', 'Finished school.'),
  AchievementDef('first_job', 'First pay packet', 'Got your first real job.'),
  AchievementDef('married', 'Married', 'Got married.'),
  AchievementDef('parent', 'A family', 'Became a parent.'),
  AchievementDef('homeowner', 'Bricks and mortar', 'Bought a home.'),
  AchievementDef('debt_free', 'In the clear', 'Cleared every debt.'),
  AchievementDef('long_life', 'Long life', 'Reached eighty.'),
  AchievementDef('full_life', 'A whole life', 'Lived from birth to death.'),
];
