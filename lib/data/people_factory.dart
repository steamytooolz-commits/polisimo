import '../core/rng/sim_rng.dart';
import '../modules/people/people_module.dart';
import '../modules/people/people_state.dart';
import '../modules/parties/party_state.dart';

/// Generates the named public figures who share the world with the player.
///
/// Twelve are alive and active at the start: a party leader, a rival from the
/// player's own party, a mayor, a minister, a newspaper editor, a union boss,
/// a donor, a backbencher, a rising organiser, a defector, a fixer and a
/// constituency neighbour. They have secret bonds and private lives from week
/// one.
List<Person> buildPeople(SimRng root, List<Party> parties, String playerPartyId) {
  final rng = root.fork('people');
  final first = [
    'Margit', 'Dessa', 'Bram', 'Ines', 'Otto', 'Selin', 'Pavel', 'Nadia',
    'Emil', 'Rosa', 'Tomas', 'Lea', 'Kai', 'Iris', 'Milo', 'Ada',
  ];
  final last = [
    'Hale', 'Okonkwo', 'Voss', 'Ferreira', 'Lund', 'Tamm', 'Berg', 'Kaur',
    'Adeyemi', 'Rowe', 'Valle', 'Sand', 'Petrov', 'Nollen', 'Brenner', 'Okafor',
  ];
  final people = <Person>[];
  final partyIds = parties.map((p) => p.id).toList();
  if (partyIds.isEmpty) partyIds.add(playerPartyId);

  String name() => '${rng.pick(first)} ${rng.pick(last)}';

  // The leader of the player's party, or the biggest party.
  final Party? leaderParty =
      parties.isEmpty ? null : parties.firstWhere((p) => p.id == playerPartyId, orElse: () => parties.first);

  people.add(Person(
    id: 'person_leader',
    name: leaderParty?.leaderName ?? name(),
    birthYear: 1958 + rng.range(-4, 4),
    background: 'Career politician',
    partyId: leaderParty?.id ?? playerPartyId,
    career: 'Party leader',
    rank: 5,
    ambition: 'Keep the leadership and win the country',
    goal: 'Hold the factions together',
    goalProgress: 20,
    secret: 'A private poll showing the party losing a third of its seats.',
    power: 78,
    wealth: 55,
    fame: 65,
    opinion: 8,
    threat: 55,
    traits: ['Controlled', 'Vain', 'Shrewd'],
    bonds: {},
  ));

  final rivalParty = partyIds.firstWhere(
    (id) => id != playerPartyId,
    orElse: () => playerPartyId,
  );

  people.addAll([
    Person(
      id: 'person_rival',
      name: name(),
      birthYear: 1968 + rng.range(-3, 3),
      background: 'Party staffer',
      partyId: playerPartyId,
      career: 'Shadow minister',
      rank: 4,
      ambition: 'The leadership',
      goal: 'Collect names for a challenge',
      goalProgress: 35,
      secret: 'A signed letter from twelve MPs, dated last spring.',
      power: 58,
      wealth: 40,
      fame: 40,
      opinion: -22,
      threat: 62,
      traits: ['Ruthless', 'Patient', 'Teetotal'],
      bonds: {},
    ),
    Person(
      id: 'person_mayor',
      name: name(),
      birthYear: 1962 + rng.range(-5, 5),
      background: 'Small business owner',
      partyId: rivalParty,
      career: 'Mayor of the capital',
      rank: 2,
      ambition: 'A seat in the house and a bigger city budget',
      goal: 'Fix the buses before the next election',
      goalProgress: 15,
      secret: 'The bus contract went to his brother-in-law.',
      power: 52,
      wealth: 62,
      fame: 30,
      opinion: -5,
      threat: 40,
      traits: ['Charming', 'Incurably late'],
      bonds: {},
    ),
    Person(
      id: 'person_minister',
      name: name(),
      birthYear: 1960 + rng.range(-4, 4),
      background: 'Civil servant',
      partyId: playerPartyId,
      career: 'Minister for transport',
      rank: 4,
      ambition: 'A quiet life and a safe seat',
      goal: 'Keep the department out of the papers',
      goalProgress: 25,
      secret: 'He signed off the bridge report without reading it.',
      power: 50,
      wealth: 45,
      fame: 25,
      opinion: 12,
      threat: 25,
      traits: ['Cautious', 'Loyal', 'Tired'],
      bonds: {},
    ),
    Person(
      id: 'person_editor',
      name: name(),
      birthYear: 1965 + rng.range(-6, 4),
      background: 'Local journalist',
      partyId: 'independent',
      career: 'Editor, The National Herald',
      rank: 3,
      ambition: 'A story that changes a government',
      goal: 'Find the second source',
      goalProgress: 40,
      secret: 'She once killed a story to protect a friend.',
      power: 60,
      wealth: 35,
      fame: 45,
      opinion: -8,
      threat: 70,
      traits: ['Relentless', 'Funny in private'],
      bonds: {},
    ),
    Person(
      id: 'person_union',
      name: name(),
      birthYear: 1958 + rng.range(-4, 6),
      background: 'Union researcher',
      partyId: playerPartyId,
      career: 'General secretary, Transport Union',
      rank: 2,
      ambition: 'A place in the history book',
      goal: 'Stop the privatisation bill',
      goalProgress: 30,
      secret: 'The strike fund is smaller than the members believe.',
      power: 47,
      wealth: 30,
      fame: 35,
      opinion: 15,
      threat: 45,
      traits: ['Stubborn', 'Generous'],
      bonds: {},
    ),
    Person(
      id: 'person_donor',
      name: name(),
      birthYear: 1955 + rng.range(-3, 5),
      background: 'Small business owner',
      partyId: 'independent',
      career: 'Donor and developer',
      rank: 1,
      ambition: 'Money and a knighthood',
      goal: 'Buy access to the planning committee',
      goalProgress: 45,
      secret: 'Two offshore accounts and a very good accountant.',
      power: 55,
      wealth: 88,
      fame: 20,
      opinion: 5,
      threat: 50,
      traits: ['Smooth', 'Impatient'],
      bonds: {},
    ),
    Person(
      id: 'person_backbencher',
      name: name(),
      birthYear: 1970 + rng.range(-6, 4),
      background: 'Teacher',
      partyId: playerPartyId,
      career: 'Backbench MP',
      rank: 3,
      ambition: 'A ministry',
      goal: 'Be seen agreeing with the leadership',
      goalProgress: 20,
      secret: 'He voted against the party in the last three budget votes.',
      power: 32,
      wealth: 22,
      fame: 18,
      opinion: 6,
      threat: 22,
      traits: ['Anxious', 'Decent'],
      bonds: {},
    ),
    Person(
      id: 'person_organiser',
      name: name(),
      birthYear: 1979 + rng.range(-5, 5),
      background: 'Campaign volunteer',
      partyId: playerPartyId,
      career: 'Regional organiser',
      rank: 0,
      ambition: 'Control of the party machine',
      goal: 'Win the target wards',
      goalProgress: 35,
      secret: 'She has been offered a job by the other side.',
      power: 24,
      wealth: 10,
      fame: 8,
      opinion: 25,
      threat: 18,
      traits: ['Relentless', 'Young for the room'],
      bonds: {},
    ),
    Person(
      id: 'person_defector',
      name: name(),
      birthYear: 1966 + rng.range(-5, 5),
      background: 'Former police officer',
      partyId: rivalParty,
      career: 'MP for the northern coast',
      rank: 3,
      ambition: 'Revenge on the old guard',
      goal: 'Make the government look weak on crime',
      goalProgress: 50,
      secret: 'He has spoken to the player\'s party about defecting.',
      power: 38,
      wealth: 34,
      fame: 26,
      opinion: -30,
      threat: 42,
      traits: ['Hard', 'Funny in private'],
      bonds: {},
    ),
    Person(
      id: 'person_fixer',
      name: name(),
      birthYear: 1972 + rng.range(-4, 4),
      background: 'Lawyer',
      partyId: 'independent',
      career: 'Lobbyist and fixer',
      rank: 1,
      ambition: 'Money and a knighthood',
      goal: 'Keep every door open',
      goalProgress: 30,
      secret: 'He keeps a ledger of every favour he has ever sold.',
      power: 45,
      wealth: 70,
      fame: 12,
      opinion: 0,
      threat: 38,
      traits: ['Smooth', 'Paranoid'],
      bonds: {},
    ),
    Person(
      id: 'person_neighbour',
      name: name(),
      birthYear: 1976 + rng.range(-4, 4),
      background: 'Doctor',
      partyId: playerPartyId,
      career: 'Councillor for the harbour ward',
      rank: 1,
      ambition: 'A city that works',
      goal: 'Fix the harbour road',
      goalProgress: 25,
      secret: 'Her clinic has been running at a loss for two years.',
      power: 22,
      wealth: 28,
      fame: 10,
      opinion: 20,
      threat: 12,
      traits: ['Patient', 'Prone to tears'],
      bonds: {},
    ),
  ]);

  // Bonds and family: the web exists before the player does anything.
  final rival = people.firstWhere((p) => p.id == 'person_rival');
  final leader = people.firstWhere((p) => p.id == 'person_leader');
  final minister = people.firstWhere((p) => p.id == 'person_minister');
  final editor = people.firstWhere((p) => p.id == 'person_editor');
  final donor = people.firstWhere((p) => p.id == 'person_donor');
  final defector = people.firstWhere((p) => p.id == 'person_defector');
  final fixer = people.firstWhere((p) => p.id == 'person_fixer');
  final organiser = people.firstWhere((p) => p.id == 'person_organiser');
  final neighbour = people.firstWhere((p) => p.id == 'person_neighbour');
  final mayor = people.firstWhere((p) => p.id == 'person_mayor');
  final union = people.firstWhere((p) => p.id == 'person_union');
  final backbencher = people.firstWhere((p) => p.id == 'person_backbencher');

  void bond(Person a, Person b, int value) {
    a.bonds[b.id] = value;
    b.bonds[a.id] = value;
  }

  bond(rival, leader, -35);
  bond(rival, organiser, 55);
  bond(leader, minister, 40);
  bond(editor, donor, 30);
  bond(donor, fixer, 65);
  bond(defector, mayor, -45);
  bond(minister, mayor, -20);
  bond(neighbour, organiser, 50);
  bond(organiser, neighbour, 50);
  bond(editor, defector, -25);
  bond(fixer, rival, 20);
  bond(leader, donor, 15);

  rival.family[editor.id] = 'sibling';
  editor.family[rival.id] = 'sibling';
  donor.family[mayor.id] = 'parent';
  mayor.family[donor.id] = 'child';

  // The public figures get the same inner life as the rest of the cast.
  void inner(
    Person p, {
    required String circle,
    required String relation,
    required String ambition,
    required String fear,
    required int mood,
    List<String>? weights,
    String? ward,
  }) {
    p
      ..circle = circle
      ..relation = relation
      ..ambitionKind = ambition
      ..fearKind = fear
      ..mood = mood
      ..homeWardId = ward;
    p.traitWeights = {
      for (final trait in p.traits) trait: 6,
      if (weights != null) for (final w in weights) w: 5,
    };
    // A stable small spread so two runs do not start identical.
    p.mood = (p.mood + rng.range(-8, 8)).clamp(0, 100).toInt();
  }

  inner(leader, circle: 'politics', relation: 'party leader', ambition: 'power', fear: 'irrelevance', mood: 48, ward: 'old_town');
  inner(rival, circle: 'politics', relation: 'rival', ambition: 'revenge', fear: 'disgrace', mood: 42, ward: 'old_town');
  inner(mayor, circle: 'politics', relation: 'mayor', ambition: 'power', fear: 'poverty', mood: 55, ward: 'rich_hill');
  inner(minister, circle: 'politics', relation: 'colleague', ambition: 'safety', fear: 'disgrace', mood: 46, ward: 'old_town');
  inner(editor, circle: 'press', relation: 'journalist', ambition: 'justice', fear: 'irrelevance', mood: 58, ward: 'old_town');
  inner(union, circle: 'union', relation: 'union boss', ambition: 'justice', fear: 'poverty', mood: 50, ward: 'docks');
  inner(donor, circle: 'work', relation: 'donor', ambition: 'wealth', fear: 'disgrace', mood: 60, ward: 'rich_hill');
  inner(backbencher, circle: 'politics', relation: 'colleague', ambition: 'safety', fear: 'loneliness', mood: 44, ward: 'outer_estates');
  inner(organiser, circle: 'politics', relation: 'organiser', ambition: 'power', fear: 'poverty', mood: 62, ward: 'outer_estates');
  inner(defector, circle: 'politics', relation: 'enemy', ambition: 'revenge', fear: 'violence', mood: 38, ward: 'docks');
  inner(fixer, circle: 'law', relation: 'fixer', ambition: 'wealth', fear: 'prison', mood: 54, ward: 'old_town');
  inner(neighbour, circle: 'work', relation: 'neighbour', ambition: 'family', fear: 'poverty', mood: 52, ward: 'docks');

  // Forty more people: the family, school, work, street, law, crime and faith
  // circles that make a life feel lived rather than administered.
  const circlePlan = <(String, String, int)>[
    ('family', 'mother', 7),
    ('family', 'father', 5),
    ('family', 'sibling', 3),
    ('school', 'school friend', 6),
    ('work', 'workmate', 7),
    ('work', 'boss', 4),
    ('street', 'neighbour', 6),
    ('street', 'landlord', 2),
    ('law', 'lawyer', 2),
    ('law', 'police detective', 2),
    ('crime', 'criminal', 4),
    ('faith', 'priest', 2),
    ('press', 'reporter', 2),
    ('union', 'shop steward', 3),
    ('politics', 'ward organiser', 3),
  ];
  final ambitionPool = [
    'power', 'wealth', 'love', 'family', 'revenge', 'fame', 'safety', 'faith', 'justice',
  ];
  const fearPool = [
    'poverty', 'disgrace', 'violence', 'loneliness', 'irrelevance', 'death',
  ];
  const wardPool = <String>[
    'old_town', 'docks', 'mill_quarter', 'rich_hill', 'outer_estates',
  ];
  var made = 0;
  for (final plan in circlePlan) {
    for (var i = 0; i < plan.$3; i++) {
      final p = Person(
        id: 'cast_${plan.$1}_${plan.$2.replaceAll(' ', '_')}_$i',
        name: name(),
        birthYear: 1960 + rng.range(-8, 30),
        background: switch (plan.$1) {
          'family' => 'Your ${plan.$2}',
          'school' => 'Met you at school in Varden',
          'work' => 'Works in the city',
          'street' => 'Lives on your street',
          'law' => 'Works in the courts',
          'crime' => 'Known in the district',
          'faith' => 'The parish priest',
          'press' => 'A reporter on the city desk',
          'union' => 'A shop steward at the docks',
          _ => 'A party member',
        },
        partyId: plan.$1 == 'politics' ? playerPartyId : 'independent',
        career: switch (plan.$1) {
          'family' => plan.$2,
          'school' => 'Old friend',
          'work' => 'Worker',
          'street' => 'Neighbour',
          'law' => plan.$2,
          'crime' => 'Fixer',
          'faith' => 'Priest',
          'press' => 'Reporter',
          'union' => 'Shop steward',
          _ => 'Organiser',
        },
        rank: plan.$1 == 'politics' ? 0 : 1,
        power: rng.range(8, 40),
        wealth: rng.range(5, 55),
        health: rng.range(55, 95),
        fame: rng.range(0, 25),
        opinion: rng.range(-15, 25),
        threat: rng.range(5, 35),
        traits: [
          rng.pick(const ['Loyal', 'Ruthless', 'Charming', 'Patient', 'Paranoid', 'Generous', 'Ambitious', 'Tired']),
          rng.pick(const ['Funny in private', 'Careful with money', 'Prone to tears', 'Hard to shock']),
        ],
        circle: plan.$1,
        relation: plan.$2,
        ambitionKind: rng.pick(ambitionPool),
        fearKind: rng.pick(fearPool),
        mood: rng.range(28, 72),
        homeWardId: rng.pick(wardPool),
        secret: rng.pick(const [
          'A debt to someone in the docks that was never written down.',
          'A letter from a former lover, kept in a shoebox.',
          'A night in a cell that was never charged.',
          'A small lie on a CV that opened one door.',
          'A favour to a councillor that was paid in cash.',
        ]),
      );
      p.traitWeights = {for (final trait in p.traits) trait: rng.range(3, 8)};
      people.add(p);
      made++;
    }
  }

  // A few bonds that exist before the player arrives.
  for (var i = 0; i < 14 && people.length > 16; i++) {
    final a = people[people.length - 1 - i];
    final b = people[rng.range(0, people.length - 1)];
    if (a.id == b.id) continue;
    final value = rng.chance(0.25) ? -rng.range(25, 70) : rng.range(25, 75);
    a.bonds[b.id] = value;
    b.bonds[a.id] = value;
  }
  // The player's own family is part of the cast, not a separate list.
  final familyNames = people.where((p) => p.circle == 'family').toList();
  for (final member in familyNames) {
    member.family[familyNames.first.id] = 'sibling';
    member.bonds[familyNames.first.id] = 55;
  }

  for (final person in people) {
    person.career = careerTitle(person.rank, person.partyId == playerPartyId);
  }
  assert(made >= 30);
  return people;
}
