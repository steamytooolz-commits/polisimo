import '../core/clock/game_clock.dart';
import '../core/difficulty.dart';
import '../core/rng/sim_rng.dart';
import '../core/state/game_state.dart';
import '../modules/corruption/corruption_state.dart';
import '../modules/diplomacy/diplomacy_state.dart';
import '../modules/economy/economy_state.dart';
import '../modules/elections/election_state.dart';
import '../modules/intelligence/intelligence_state.dart';
import '../modules/legacy/legacy_state.dart';
import '../modules/legislature/legislature_state.dart';
import '../modules/life/life_state.dart';
import '../modules/campaign/campaign_state.dart';
import '../modules/cast/cast_state.dart';
import '../modules/city/city_state.dart';
import '../modules/conditions/conditions_state.dart';
import '../modules/crime/crime_state.dart';
import '../modules/dynasty/dynasty_state.dart';
import '../modules/plots/plot_state.dart';
import '../modules/syndicate/syndicate_state.dart';
import '../modules/media/media_state.dart';
import '../modules/offices/office_state.dart';
import '../modules/parties/party_state.dart';
import '../modules/people/people_state.dart';
import '../modules/press/press_state.dart';
import '../modules/patronage/patronage_state.dart';
import '../modules/persona/persona_state.dart';
import '../modules/relationships/relationship_state.dart';
import '../modules/security/security_state.dart';
import 'character_options.dart';
import 'people_factory.dart';

class NewGameConfig {
  final String playerName;
  final String gender;
  final String backgroundId;
  final String regionId;
  final String partyId;
  final String ideologyId;
  final Difficulty difficulty;
  final bool ironman;
  final String seedPhrase;

  /// Start at birth and live a whole life. False starts at 22, in politics.
  final bool startAtBirth;

  const NewGameConfig({
    required this.playerName,
    this.gender = 'other',
    this.backgroundId = 'activist',
    this.regionId = 'capital',
    this.partyId = 'unity',
    this.ideologyId = 'social_democrat',
    this.difficulty = Difficulty.normal,
    this.ironman = false,
    this.startAtBirth = false,
    required this.seedPhrase,
  });
}

/// Builds a fresh world. All authored content lives in the data layer so the
/// simulation modules stay purely mechanical.
class WorldFactory {
  static const int startYear = 1998;
  static const int startAge = 22;

  static GameState build(NewGameConfig config) {
    final rootSeed = SimRng.hashString(config.seedPhrase);
    final rng = SimRng(rootSeed).fork('world');
    final background = backgrounds.firstWhere(
      (b) => b.id == config.backgroundId,
      orElse: () => backgrounds.first,
    );
    final region = regions.firstWhere(
      (r) => r.id == config.regionId,
      orElse: () => regions.first,
    );
    final ideology = ideologyPresets.firstWhere(
      (i) => i.id == config.ideologyId,
      orElse: () => ideologyPresets.first,
    );

    final startAtBirth = config.startAtBirth;
    final persona = PersonaState(
      name: config.playerName.trim().isEmpty ? 'Alex Nollen' : config.playerName.trim(),
      birthYear: startAtBirth ? startYear : startYear - startAge,
      gender: config.gender,
      background: background.name,
      region: region.name,
      charisma: (42 + (background.stats['charisma'] ?? 0)).clamp(5, 95),
      intellect: (42 + (background.stats['intellect'] ?? 0)).clamp(5, 95),
      integrity: (50 + (background.stats['integrity'] ?? 0)).clamp(5, 95),
      ruthlessness: (35 + (background.stats['ruthlessness'] ?? 0)).clamp(5, 95),
      cash: startAtBirth ? 0 : config.difficulty.startingCash + background.cashBonus,
      influence: startAtBirth ? 0 : 10 + background.influenceBonus,
      fame: startAtBirth ? 0 : 5,
      approval: startAtBirth ? 0 : 35,
      office: startAtBirth ? Office.citizen : Office.partyWorker,
      officeSinceYear: startYear,
      traits: List<String>.from(background.traits),
      skills: {
        'oratory': 10 + (background.stats['charisma'] ?? 0),
        'fundraising': 10 + (background.stats['charisma'] ?? 0) ~/ 2,
        'dealMaking': 10 + (background.stats['intellect'] ?? 0) ~/ 2,
        'spin': 10 + (background.stats['ruthlessness'] ?? 0) ~/ 2,
      },
    );

    final parties = _buildParties(rng);
    final constituencies = _buildConstituencies(rng, config.partyId, region);
    final npcs = _buildNpcs(rng, persona, config);
    final peopleCast = buildPeople(rng, parties, config.partyId);
    final cast = _initialCast(rng, peopleCast, startYear, startAtBirth);
    final seat = constituencies.firstWhere((c) => c.hasPlayerSeat,
        orElse: () => constituencies.first);
    seat.hasPlayerSeat = false;

    return GameState(
      seed: '$rootSeed',
      seedPhrase: config.seedPhrase,
      difficulty: config.difficulty,
      ironman: config.ironman,
      clock: GameClock(year: startYear, week: 1),
      persona: persona,
      relationships: RelationshipState(npcs: npcs),
      parties: PartyState(
        parties: parties,
        playerPartyId: config.partyId,
        playerIdeology: ideology.ideology,
        standing: 30,
        discipline: 60,
      ),
      elections: ElectionState(
        constituencies: constituencies,
        playerConstituencyId: seat.id,
        campaignStrategy: 'grassroots',
      ),
      legislature: LegislatureState(
        totalSeats: 300,
        partySeats: {for (final p in parties) p.id: p.seats},
        gridlock: 30,
      ),
      economy: EconomyState(),
      media: MediaState(
        outlets: [
          MediaOutlet(id: 'herald', name: 'The National Herald', kind: 'print', bias: 10, reach: 80, relationship: 45),
          MediaOutlet(id: 'pulse', name: 'Pulse TV', kind: 'tv', bias: -15, reach: 90, relationship: 40),
          MediaOutlet(id: 'wire', name: 'The Wire', kind: 'digital', bias: 0, reach: 60, relationship: 45),
          MediaOutlet(id: 'talk', name: 'Radio Free Air', kind: 'radio', bias: 20, reach: 45, relationship: 50),
        ],
        pressRelations: 45,
        socialFollowing: 800,
      ),
      corruption: CorruptionState(),
      security: SecurityState(),
      diplomacy: DiplomacyState(
        countries: [
          Country(id: 'norvale', name: 'Norvale', posture: 'ally', relation: 55, ally: true, trade: 60, military: 55),
          Country(id: 'karsk', name: 'Karsk Federation', posture: 'rival', relation: -40, trade: 25, military: 80),
          Country(id: 'solmara', name: 'Solmara', posture: 'trade', relation: 25, trade: 55, military: 40),
          Country(id: 'military', name: 'The Officer Corps', posture: 'domestic', relation: 55, trade: 0, military: 90),
        ],
        reputation: 50,
      ),
      intelligence: IntelligenceState(),
      patronage: PatronageState(),
      legacy: LegacyState(),
      people: PeopleState(people: peopleCast),
      campaign: CampaignState()..setPlayerParty(config.partyId),
      office: OfficeState(office: Office.partyWorker.name),
      press: PressState(),
      cast: cast,
      city: CityState.seedDefault(),
      conditions: ConditionsState(),
      crime: CrimeState(),
      plots: PlotState(),
      syndicate: SyndicateState(),
      dynasty: DynastyState(familyName: persona.name.split(' ').last, founderName: persona.name),
      life: startAtBirth
          ? _buildLife(rng, persona, startYear)
          : LifeState(
              birthYear: persona.birthYear,
              health: persona.health,
              happiness: persona.mentalHealth,
              smarts: persona.intellect,
              looks: persona.charisma,
              reputation: persona.approval,
              education: 'university',
              job: persona.office.title,
              salary: persona.office.annualSalary,
              employed: true,
              home: 'rented flat',
              politicsStarted: true,
              politicsStartAge: 22,
              lastEventYear: startYear,
            ),
    )
      ..log(
        'world',
        startAtBirth
            ? 'You were born in ${region.name} in $startYear.'
            : 'You joined the ${parties.firstWhere((p) => p.id == config.partyId).name} '
                'as a party worker in ${region.name}.',
      )
      ..log('world', 'Difficulty: ${config.difficulty.label}. Seed: ${config.seedPhrase}.');
  }

  /// Three people are waiting when the game opens. They are not a tutorial:
  /// each one is a real choice from the life the player is about to live.
  static CastState _initialCast(
    SimRng rng,
    List<Person> people,
    int year,
    bool atBirth,
  ) {
    final cast = CastState();
    final family = people.where((p) => p.circle == 'family').toList();
    final work = people.where((p) => p.circle == 'work' || p.circle == 'school').toList();
    final rival = people.where((p) => p.id == 'person_rival').toList();
    final press = people.where((p) => p.circle == 'press').toList();
    if (family.isNotEmpty) {
      final p = family.first;
      cast.addMessage(CastMessage(
        id: 'msg_open_family',
        fromId: p.id,
        year: year,
        week: 1,
        kind: 'letter',
        subject: atBirth ? 'For when you are old enough' : 'The box in the hall',
        body: atBirth
            ? 'I am writing this the week you were born, which is a strange thing to do. '
                'The flat is small and the boiler is loud. If you ever need to know where you '
                'come from, start here: $p.name, $year, Varden.'
            : 'There is a box in the hall with your name on it. It has been there since ${year - 3}. '
                'I did not open it and neither should you until you have read the letter inside. '
                'Come for lunch on Sunday. $p.name.',
      ));
    }
    if (work.isNotEmpty) {
      final p = work.first;
      cast.addMessage(CastMessage(
        id: 'msg_open_work',
        fromId: p.id,
        year: year,
        week: 1,
        kind: 'text',
        subject: 'The shift rota, and a question',
        body: 'They have moved me to the late shift in ${p.homeWardId ?? 'the docks'}. '
            'I can cover for you on Thursday, but I need the favour back before the end of '
            'the month. Not money. A name. $p.name, $year.',
      ));
    }
    if (rival.isNotEmpty) {
      final p = rival.first;
      cast.addMessage(CastMessage(
        id: 'msg_open_rival',
        fromId: p.id,
        year: year,
        week: 1,
        kind: 'warning',
        subject: 'A word before the meeting',
        body: 'Two people in the party have asked me what you are like. I told them the truth: '
            'you are careful. That is not always a compliment in this building. '
            'I will see you in the room. $p.name, $year.',
      ));
    }
    if (cast.inbox.isEmpty && press.isNotEmpty) {
      final p = press.first;
      cast.addMessage(CastMessage(
        id: 'msg_open_press',
        fromId: p.id,
        year: year,
        week: 1,
        kind: 'note',
        subject: 'A name I keep hearing',
        body: 'Your name came up twice this week, in two different rooms. I do not have a story '
            'yet. I have a question: what would you like people to know about you? $p.name.',
      ));
    }
    return cast;
  }

  static LifeState _buildLife(SimRng rng, PersonaState persona, int year) {
    String name() => '${rng.pick(firstNames)} ${rng.pick(lastNames)}';
    final people = <LifePerson>[
      LifePerson(
        id: 'life_mother',
        name: name(),
        relation: 'mother',
        birthYear: year - rng.range(24, 38),
        closeness: 80,
        job: rng.pick(const ['Nurse', 'Teacher', 'Shop worker', 'Clerk', 'Homemaker']),
      ),
      LifePerson(
        id: 'life_father',
        name: name(),
        relation: 'father',
        birthYear: year - rng.range(25, 42),
        closeness: 70,
        job: rng.pick(const ['Factory worker', 'Driver', 'Carpenter', 'Clerk', 'Engineer']),
      ),
    ];
    if (rng.chance(0.65)) {
      people.add(LifePerson(
        id: 'life_sibling',
        name: name(),
        relation: 'sibling',
        birthYear: year + rng.range(-3, 4),
        closeness: 65,
        job: 'Child',
      ));
    }
    return LifeState(
      birthYear: year,
      health: 85,
      happiness: 75,
      smarts: 50,
      looks: 55,
      reputation: 50,
      home: 'family home',
      people: people,
      lastEventYear: year - 1,
      log: [LifeLogEntry(year: year, text: 'You were born.', kind: 'start')],
    );
  }

  static List<Party> _buildParties(SimRng rng) {
    Party factional(
      String id,
      String name,
      String abbrev,
      Ideology ideology,
      int seats,
      int support,
      String leader,
      List<List<String>> factionSpecs,
    ) {
      final factions = <Faction>[];
      for (var i = 0; i < factionSpecs.length; i++) {
        final spec = factionSpecs[i];
        factions.add(Faction(
          id: '${id}_${spec[0].toLowerCase().replaceAll(' ', '_')}',
          name: spec[0],
          ideology: Ideology(
            economy: (ideology.economy + int.parse(spec[1])).clamp(-100, 100),
            social: (ideology.social + int.parse(spec[2])).clamp(-100, 100),
            authority: (ideology.authority + int.parse(spec[3])).clamp(-100, 100),
            environment: ideology.environment,
            nationalism: ideology.nationalism,
          ),
          loyalty: 55 + rng.range(-10, 20),
          size: int.parse(spec[4]),
        ));
      }
      return Party(
        id: id,
        name: name,
        abbrev: abbrev,
        ideology: ideology,
        factions: factions,
        seats: seats,
        support: support,
        leaderName: leader,
        leaderNpcId: '${id}_leader',
      );
    }

    return [
      factional(
        'unity',
        'National Unity Party',
        'NUP',
        const Ideology(economy: 30, social: 20, authority: 25, environment: 30, nationalism: 50),
        102,
        33,
        'Margit Hale',
        [
          ['Modernisers', '-25', '-20', '-15', '35'],
          ['Traditionalists', '15', '25', '20', '45'],
          ['Regional barons', '5', '10', '15', '20'],
        ],
      ),
      factional(
        'labour',
        'Labour Alliance',
        'LA',
        const Ideology(economy: -42, social: -25, authority: 5, environment: 50, nationalism: 20),
        90,
        30,
        'Dessa Okonkwo',
        [
          ['Trade unionists', '-10', '5', '10', '45'],
          ['Social liberals', '5', '-30', '-25', '35'],
          ['Militant left', '-20', '5', '10', '20'],
        ],
      ),
      factional(
        'freedom',
        'Freedom Front',
        'FF',
        const Ideology(economy: 65, social: -15, authority: -45, environment: 20, nationalism: 25),
        36,
        12,
        'Cato Brendel',
        [
          ['Deregulators', '10', '0', '-10', '55'],
          ['Civil libertarians', '0', '-35', '-20', '45'],
        ],
      ),
      factional(
        'national',
        'National Renewal',
        'NR',
        const Ideology(economy: 15, social: 55, authority: 50, environment: 10, nationalism: 85),
        60,
        17,
        'Viktor Rask',
        [
          ['Hardliners', '5', '20', '20', '55'],
          ['Soft nationalists', '-5', '-10', '-10', '45'],
        ],
      ),
      factional(
        'green',
        'Green Future',
        'GF',
        const Ideology(economy: -28, social: -55, authority: -30, environment: 85, nationalism: 5),
        12,
        8,
        'Iris Venn',
        [
          ['Fundamentalists', '-10', '-10', '-5', '50'],
          ['Pragmatists', '15', '5', '10', '50'],
        ],
      ),
    ];
  }

  static List<Constituency> _buildConstituencies(SimRng rng, String playerPartyId, RegionOption home) {
    const placeNames = [
      'Ashford', 'Bellwick', 'Carrow', 'Dunmoor', 'Eastvale', 'Fenwick', 'Garrow', 'Halloway',
      'Ironbridge', 'Jarrow', 'Kelborne', 'Lowmarsh', 'Millvale', 'Northgate', 'Oakhurst',
      'Pellham', 'Quarry Hill', 'Redmoor', 'Stonebury', 'Thornby', 'Uxbridge', 'Varden',
      'Westmere', 'Yarrow', 'Zelston', 'Amberley', 'Brackwater', 'Coldharbour', 'Drayton',
      'Elmsworth', 'Fairhaven', 'Grimsby Green', 'Harrowell', 'Inchcombe', 'Jesmond',
      'Kirkdale', 'Langmere', 'Mossley', 'Netherby', 'Oldcastle',
    ];
    final partyIds = ['unity', 'labour', 'freedom', 'national', 'green'];
    final list = <Constituency>[];
    for (var i = 0; i < placeNames.length; i++) {
      final region = regions[i % regions.length];
      final incumbent = partyIds[rng.range(0, partyIds.length - 1)];
      list.add(Constituency(
        id: 'seat_$i',
        name: '${placeNames[i]}${region.id == 'capital' ? ' Central' : ''}',
        region: region.name,
        incumbentPartyId: incumbent,
        margin: double.parse((rng.rangeDouble(0.4, 14)).toStringAsFixed(1)),
        turnout: region.turnout + rng.range(-5, 5),
        gerrymander: rng.chance(0.15) ? rng.range(1, 5) : 0,
        population: rng.range(55, 130) * 1000,
      ));
    }
    final homeSeat = list.firstWhere(
      (c) => c.region == home.name,
      orElse: () => list.first,
    );
    return [
      for (final c in list)
        c.id == homeSeat.id
            ? Constituency(
                id: c.id,
                name: c.name,
                region: c.region,
                incumbentPartyId: playerPartyId,
                margin: c.margin,
                turnout: c.turnout,
                gerrymander: c.gerrymander,
                population: c.population,
                hasPlayerSeat: true,
              )
            : c,
    ];
  }

  static List<Npc> _buildNpcs(SimRng rng, PersonaState persona, NewGameConfig config) {
    String name() => '${rng.pick(firstNames)} ${rng.pick(lastNames)}';
    final npcs = <Npc>[
      Npc(
        id: 'npc_spouse',
        name: name(),
        role: NpcRoles.spouse,
        age: persona.age(startYear) + rng.range(-3, 4),
        loyalty: 70,
        affection: 75,
        power: 20,
        wealth: 30,
      ),
      Npc(
        id: 'npc_parent',
        name: name(),
        role: NpcRoles.parent,
        age: persona.age(startYear) + rng.range(25, 32),
        loyalty: 85,
        affection: 85,
        power: 15,
        wealth: 25,
      ),
      Npc(
        id: 'npc_mentor',
        name: name(),
        role: NpcRoles.mentor,
        age: persona.age(startYear) + rng.range(18, 26),
        loyalty: 65,
        affection: 60,
        power: 55,
        wealth: 60,
        partyId: config.partyId,
      ),
      Npc(
        id: 'npc_rival',
        name: name(),
        role: NpcRoles.rival,
        age: persona.age(startYear) + rng.range(-2, 6),
        loyalty: 12,
        affection: 20,
        power: 45,
        wealth: 45,
        partyId: config.partyId,
      ),
      Npc(
        id: 'npc_friend',
        name: name(),
        role: NpcRoles.friend,
        age: persona.age(startYear) + rng.range(-5, 5),
        loyalty: 75,
        affection: 80,
        power: 25,
        wealth: 30,
      ),
      Npc(
        id: 'npc_boss',
        name: name(),
        role: NpcRoles.partyBoss,
        age: persona.age(startYear) + rng.range(15, 25),
        loyalty: 40,
        affection: 40,
        power: 70,
        wealth: 70,
        partyId: config.partyId,
      ),
      Npc(
        id: 'npc_journalist',
        name: name(),
        role: NpcRoles.journalist,
        age: persona.age(startYear) + rng.range(-4, 8),
        loyalty: 30,
        affection: 45,
        power: 50,
        wealth: 35,
      ),
      Npc(
        id: 'npc_donor',
        name: name(),
        role: NpcRoles.donor,
        age: persona.age(startYear) + rng.range(10, 25),
        loyalty: 35,
        affection: 35,
        power: 60,
        wealth: 90,
      ),
      Npc(
        id: 'npc_fixer',
        name: name(),
        role: NpcRoles.fixer,
        age: persona.age(startYear) + rng.range(0, 10),
        loyalty: 50,
        affection: 40,
        power: 40,
        wealth: 55,
      ),
    ];
    if (rng.chance(0.7)) {
      npcs.add(Npc(
        id: 'npc_sibling',
        name: name(),
        role: NpcRoles.sibling,
        age: persona.age(startYear) + rng.range(-6, 6),
        loyalty: 70,
        affection: 70,
        power: 25,
        wealth: 25,
      ));
    }
    return npcs;
  }
}
