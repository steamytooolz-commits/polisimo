import 'dart:convert';

import '../clock/game_clock.dart';
import '../decision_card.dart';
import '../difficulty.dart';
import '../rng/sim_rng.dart';
import '../../modules/corruption/corruption_state.dart';
import '../../modules/diplomacy/diplomacy_state.dart';
import '../../modules/economy/economy_state.dart';
import '../../modules/elections/election_state.dart';
import '../../modules/intelligence/intelligence_state.dart';
import '../../modules/legacy/legacy_state.dart';
import '../../modules/life/life_state.dart';
import '../../modules/map/map_state.dart';
import '../../modules/legislature/legislature_state.dart';
import '../../modules/media/media_state.dart';
import '../../modules/parties/party_state.dart';
import '../../modules/patronage/patronage_state.dart';
import '../../modules/campaign/campaign_state.dart';
import '../../modules/cast/cast_state.dart';
import '../../modules/city/city_state.dart';
import '../../modules/conditions/conditions_state.dart';
import '../../modules/crime/crime_state.dart';
import '../../modules/dynasty/dynasty_state.dart';
import '../../modules/plots/plot_state.dart';
import '../../modules/syndicate/syndicate_state.dart';
import '../../modules/offices/office_state.dart';
import '../../modules/people/people_state.dart';
import '../../modules/persona/persona_state.dart';
import '../../modules/press/press_state.dart';
import '../../modules/relationships/relationship_state.dart';
import '../../modules/security/security_state.dart';

/// One line in the history log. [cause] is what makes the "why" panel possible:
/// it records the event or condition behind a change.
class ChronicleEntry {
  final int tick;
  final String module;
  final String text;
  final String? cause;

  const ChronicleEntry({
    required this.tick,
    required this.module,
    required this.text,
    this.cause,
  });

  Map<String, Object?> toJson() => {
        'tick': tick,
        'module': module,
        'text': text,
        'cause': cause,
      };

  static ChronicleEntry fromJson(Map<String, Object?> json) => ChronicleEntry(
        tick: (json['tick'] as num?)?.toInt() ?? 0,
        module: json['module'] as String? ?? '',
        text: json['text'] as String? ?? '',
        cause: json['cause'] as String?,
      );
}

/// The whole simulation as data. Modules own their slice and nothing else.
class GameState {
  final String seed;
  final String seedPhrase;
  int tick;
  Difficulty difficulty;
  bool ironman;
  GameClock clock;

  PersonaState persona;
  RelationshipState relationships;
  PartyState parties;
  ElectionState elections;
  LegislatureState legislature;
  EconomyState economy;
  MediaState media;
  CorruptionState corruption;
  SecurityState security;
  DiplomacyState diplomacy;
  IntelligenceState intelligence;
  PatronageState patronage;
  LegacyState legacy;
  PeopleState people;
  CampaignState campaign;
  OfficeState office;
  PressState press;
  MapState map;
  LifeState life;
  CastState cast;
  CityState city;
  ConditionsState conditions;
  CrimeState crime;
  PlotState plots;
  DynastyState dynasty;
  SyndicateState syndicate;

  List<DecisionCard> pendingCards;
  List<ChronicleEntry> chronicle;

  /// Authored story cards already used, so they never repeat in one career.
  List<String> storySeen;
  Map<String, Object?> rngStreams;
  int version;

  /// Tick when an heir took over. Legacy uses it to keep the book open.
  int heirTookOverTick = -1;

  /// The four-card guide is shown once per new life.
  bool guideSeen;

  GameState({
    required this.seed,
    required this.seedPhrase,
    required this.persona,
    required this.relationships,
    required this.parties,
    required this.elections,
    required this.legislature,
    required this.economy,
    required this.media,
    required this.corruption,
    required this.security,
    required this.diplomacy,
    required this.intelligence,
    required this.patronage,
    required this.legacy,
    PeopleState? people,
    CampaignState? campaign,
    OfficeState? office,
    PressState? press,
    MapState? map,
    LifeState? life,
    CastState? cast,
    CityState? city,
    ConditionsState? conditions,
    CrimeState? crime,
    PlotState? plots,
    DynastyState? dynasty,
    SyndicateState? syndicate,
    this.tick = 0,
    this.difficulty = Difficulty.normal,
    this.ironman = false,
    GameClock? clock,
    List<DecisionCard>? pendingCards,
    List<ChronicleEntry>? chronicle,
    List<String>? storySeen,
    Map<String, Object?>? rngStreams,
    this.guideSeen = false,
    this.version = currentVersion,
  })  : clock = clock ?? GameClock(),
        people = people ?? PeopleState(),
        campaign = campaign ?? CampaignState(),
        office = office ?? OfficeState(),
        press = press ?? PressState(),
        map = map ?? MapState(),
        life = life ?? LifeState(birthYear: persona.birthYear),
        cast = cast ?? CastState(),
        city = city ?? CityState.seedDefault(),
        conditions = conditions ?? ConditionsState(),
        crime = crime ?? CrimeState(),
        plots = plots ?? PlotState(),
        dynasty = dynasty ?? DynastyState(),
        syndicate = syndicate ?? SyndicateState(),
        pendingCards = pendingCards ?? [],
        chronicle = chronicle ?? [],
        storySeen = storySeen ?? [],
        rngStreams = rngStreams ?? {};

  /// Save format version. Version 2 added the life sim and the living map.
  /// Version 3 adds the living cast, the city, conditions, crime, plots and
  /// the dynasty. Version 4 adds the syndicate and skill milestones. Version 5
  /// adds the secret carrier trail, the police witness path and the first-run guide.
  static const int currentVersion = 5;

  int get year => clock.year;
  int get week => clock.week;
  int get age => clock.ageOf(persona.birthYear);
  bool get isOver => legacy.gameOver || !persona.alive;

  void log(String module, String text, {String? cause}) {
    chronicle.add(ChronicleEntry(tick: tick, module: module, text: text, cause: cause));
    if (chronicle.length > 400) {
      chronicle.removeRange(0, chronicle.length - 400);
    }
  }

  static int seedFromPhrase(String phrase) {
    var hash = 0x811C9DC5;
    for (final unit in phrase.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7FFFFFFF;
    }
    return hash;
  }

  Map<String, Object?> rngJsonFor(String stream) => rngStreams[stream] as Map<String, Object?>? ??
      {
        'seed': seedFromPhrase('$seedPhrase/$stream'),
        'stream': stream,
        's0': (seedFromPhrase('$seedPhrase/$stream') * 6364136223846793005 + 1) & 0x7FFFFFFFFFFFFFFF,
        's1': (seedFromPhrase('$seedPhrase/$stream') * 1442695040888963407 + 3) & 0x7FFFFFFFFFFFFFFF,
        'calls': 0,
      };

  void storeRng(String stream, SimRng rng) {
    rngStreams[stream] = rng.toJson();
  }

  Map<String, Object?> toJson() => {
        'version': version,
        'seed': seed,
        'seedPhrase': seedPhrase,
        'tick': tick,
        'difficulty': difficulty.name,
        'ironman': ironman,
        'clock': clock.toJson(),
        'persona': persona.toJson(),
        'relationships': relationships.toJson(),
        'parties': parties.toJson(),
        'elections': elections.toJson(),
        'legislature': legislature.toJson(),
        'economy': economy.toJson(),
        'media': media.toJson(),
        'corruption': corruption.toJson(),
        'security': security.toJson(),
        'diplomacy': diplomacy.toJson(),
        'intelligence': intelligence.toJson(),
        'patronage': patronage.toJson(),
        'legacy': legacy.toJson(),
        'people': people.toJson(),
        'campaign': campaign.toJson(),
        'office': office.toJson(),
        'press': press.toJson(),
        'map': map.toJson(),
        'life': life.toJson(),
        'cast': cast.toJson(),
        'city': city.toJson(),
        'conditions': conditions.toJson(),
        'crime': crime.toJson(),
        'plots': plots.toJson(),
        'dynasty': dynasty.toJson(),
        'syndicate': syndicate.toJson(),
        'pendingCards': pendingCards.map((c) => c.toJson()).toList(),
        'chronicle': chronicle.map((c) => c.toJson()).toList(),
        'storySeen': storySeen,
        'rngStreams': rngStreams,
        'guideSeen': guideSeen,
      };

  String toJsonString() => jsonEncode(toJson());

  static GameState fromJson(Map<String, Object?> json) {
    Map<String, Object?> section(String key) =>
        Map<String, Object?>.from((json[key] as Map?) ?? const {});
    final version = (json['version'] as num?)?.toInt() ?? 1;
    if (version > currentVersion) {
      throw const FormatException(
        'This save was made by a newer version of Polisim. Update the app to load it.',
      );
    }
    final clock = GameClock.fromJson(section('clock'));
    final persona = PersonaState.fromJson(section('persona'));
    if (version < 4) persona.ensureSkillTracks();
    final life = json['life'] is Map
        ? LifeState.fromJson(section('life'))
        : _migrateLife(persona, clock);
    return GameState(
      version: currentVersion,
      seed: json['seed'] as String? ?? '0',
      seedPhrase: json['seedPhrase'] as String? ?? 'polisim',
      tick: (json['tick'] as num?)?.toInt() ?? 0,
      difficulty: difficultyFromName(json['difficulty'] as String? ?? 'normal'),
      ironman: json['ironman'] as bool? ?? false,
      clock: clock,
      persona: persona,
      life: life,
      cast: json['cast'] is Map ? CastState.fromJson(section('cast')) : CastState(),
      city: json['city'] is Map ? CityState.fromJson(section('city')) : CityState.seedDefault(),
      conditions: json['conditions'] is Map
          ? ConditionsState.fromJson(section('conditions'))
          : ConditionsState(),
      crime: json['crime'] is Map ? CrimeState.fromJson(section('crime')) : CrimeState(),
      plots: json['plots'] is Map ? PlotState.fromJson(section('plots')) : PlotState(),
      dynasty:
          json['dynasty'] is Map ? DynastyState.fromJson(section('dynasty')) : DynastyState(),
      syndicate: json['syndicate'] is Map
          ? SyndicateState.fromJson(section('syndicate'))
          : SyndicateState(),
      relationships: RelationshipState.fromJson(section('relationships')),
      parties: PartyState.fromJson(section('parties')),
      elections: ElectionState.fromJson(section('elections')),
      legislature: LegislatureState.fromJson(section('legislature')),
      economy: EconomyState.fromJson(section('economy')),
      media: MediaState.fromJson(section('media')),
      corruption: CorruptionState.fromJson(section('corruption')),
      security: SecurityState.fromJson(section('security')),
      diplomacy: DiplomacyState.fromJson(section('diplomacy')),
      intelligence: IntelligenceState.fromJson(section('intelligence')),
      patronage: PatronageState.fromJson(section('patronage')),
      legacy: LegacyState.fromJson(section('legacy')),
      people: PeopleState.fromJson(section('people')),
      campaign: CampaignState.fromJson(section('campaign')),
      office: OfficeState.fromJson(section('office')),
      press: PressState.fromJson(section('press')),
      map: MapState.fromJson(section('map')),
      pendingCards: ((json['pendingCards'] as List?) ?? const [])
          .map((e) => DecisionCard.fromJson(Map<String, Object?>.from(e as Map)))
          .toList(),
      chronicle: ((json['chronicle'] as List?) ?? const [])
          .map((e) => ChronicleEntry.fromJson(Map<String, Object?>.from(e as Map)))
          .toList(),
      storySeen: ((json['storySeen'] as List?) ?? const []).map((e) => e.toString()).toList(),
      rngStreams: Map<String, Object?>.from((json['rngStreams'] as Map?) ?? const {}),
      // A save from before the guide is an existing life, not a first run.
      guideSeen: version < 5 ? true : (json['guideSeen'] as bool? ?? false),
    );
  }

  /// Version 1 saves had no life slice. Keep the career and build a life at the
  /// player's current age, with politics already under way.
  static LifeState _migrateLife(PersonaState persona, GameClock clock) {
    final age = clock.ageOf(persona.birthYear);
    return LifeState(
      birthYear: persona.birthYear,
      health: persona.health,
      happiness: persona.mentalHealth,
      smarts: persona.intellect,
      looks: persona.charisma,
      reputation: persona.approval,
      education: 'university',
      job: persona.office.title,
      salary: persona.office.annualSalary,
      employed: persona.office != Office.citizen,
      home: 'rented flat',
      politicsStarted: true,
      politicsStartAge: age < 22 ? age : 22,
      lastEventYear: clock.year,
      log: [
        LifeLogEntry(
          year: clock.year,
          text: 'Life migrated from an older save at age $age.',
          kind: 'migration',
        ),
      ],
    );
  }

  static GameState fromJsonString(String source) =>
      fromJson(Map<String, Object?>.from(jsonDecode(source) as Map));

  /// Temporary event name used by the debug panel when a state is restored.
  static const String loadedEvent = 'StateLoaded';
}
