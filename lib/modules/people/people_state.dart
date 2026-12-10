/// A named person in the political world.
///
/// Unlike [Npc] (family and staff close to the player) these are public
/// figures: rivals, faction leaders, mayors, editors. They have their own
/// careers, memories and opinions, and they act every week whether the player
/// watches or not.
class MemoryEntry {
  final int year;
  final int week;

  /// What the player (or another person) did, in the world's voice.
  final String text;

  /// Effect on the person's opinion of the player at the time.
  final int delta;
  final String kind;

  const MemoryEntry({
    required this.year,
    required this.week,
    required this.text,
    required this.delta,
    this.kind = 'act',
  });

  Map<String, Object?> toJson() => {
        'year': year,
        'week': week,
        'text': text,
        'delta': delta,
        'kind': kind,
      };

  static MemoryEntry fromJson(Map<String, Object?> json) => MemoryEntry(
        year: (json['year'] as num?)?.toInt() ?? 0,
        week: (json['week'] as num?)?.toInt() ?? 0,
        text: json['text'] as String? ?? '',
        delta: (json['delta'] as num?)?.toInt() ?? 0,
        kind: json['kind'] as String? ?? 'act',
      );
}

class Person {
  final String id;
  String name;
  int birthYear;
  String background;
  String partyId;

  /// Career title shown in the UI, e.g. "Shadow transport minister".
  String career;

  /// 0 organiser, 1 ward councillor, 2 mayor, 3 MP, 4 minister, 5 party
  /// leader, 6 president. Mirror of the player's ladder so jumps are readable.
  int rank;

  /// What they are trying to get in the next few years.
  String ambition;

  /// What they are doing about it right now.
  String goal;
  int goalProgress;

  /// One private thing they would rather you did not know.
  String secret;
  int secretKnown; // 0 the world keeps it, 1 the player found it

  /// Where they sit in the player's life: family, school, work, street,
  /// politics, press, law, crime, faith or union.
  String circle;

  /// How they are connected: mother, friend, colleague, rival, fixer.
  String relation;

  /// The district they live in, by id in [CityState].
  String? homeWardId;

  /// 0-100. What today feels like to them, separate from their opinion of you.
  int mood;

  /// What they are afraid of losing. It bends every choice they make.
  String fearKind;

  /// power, wealth, love, family, revenge, fame, safety, faith, justice, chaos.
  String ambitionKind;

  /// The plan they are running now. Empty when they are between plans.
  String planVerb;
  String? planTargetId;
  int planStep;
  int planSteps;

  /// Secrets they hold about other people, by id in [CastState].
  List<String> secretIds;

  /// Trait name to a bias weight used by the monthly motive pass.
  Map<String, int> traitWeights;

  /// 0-100. Public weight: seats, money, press access.
  int power;
  int wealth;
  int health;
  int fame;

  /// -100 (you ruined my life) .. +100 (I owe you everything).
  int opinion;

  /// How much they can hurt the player if they turn.
  int threat;

  /// Personality labels, shown in the bio.
  List<String> traits;

  /// Bonds to other people by id: -100 feud .. +100 alliance.
  Map<String, int> bonds;

  /// personId -> 'spouse', 'child', 'sibling', 'parent'.
  Map<String, String> family;

  List<MemoryEntry> memory;

  int lastActedTick;
  bool alive;
  bool retired;

  Person({
    required this.id,
    required this.name,
    required this.birthYear,
    this.background = 'Party staffer',
    this.partyId = 'unity',
    this.career = 'Organiser',
    this.rank = 0,
    this.ambition = 'A seat of my own',
    this.goal = 'Build a base',
    this.goalProgress = 0,
    this.secret = 'An unpaid loan from a friend in construction.',
    this.secretKnown = 0,
    this.circle = 'politics',
    this.relation = 'colleague',
    this.homeWardId,
    this.mood = 50,
    this.fearKind = 'disgrace',
    this.ambitionKind = 'power',
    this.planVerb = '',
    this.planTargetId,
    this.planStep = 0,
    this.planSteps = 0,
    List<String>? secretIds,
    Map<String, int>? traitWeights,
    this.power = 30,
    this.wealth = 20,
    this.health = 80,
    this.fame = 10,
    this.opinion = 0,
    this.threat = 20,
    List<String>? traits,
    Map<String, int>? bonds,
    Map<String, String>? family,
    List<MemoryEntry>? memory,
    this.lastActedTick = 0,
    this.alive = true,
    this.retired = false,
  })  : traits = traits ?? [],
        bonds = bonds ?? {},
        family = family ?? {},
        memory = memory ?? [],
        secretIds = secretIds ?? [],
        traitWeights = traitWeights ?? {};

  int age(int year) => year - birthYear;

  bool get isHostile => opinion <= -35;

  bool get isAlly => opinion >= 35;

  String get opinionLabel {
    if (opinion >= 60) return 'Owes you';
    if (opinion >= 30) return 'Friendly';
    if (opinion > -20) return 'Neutral';
    if (opinion > -55) return 'Sour';
    return 'Hostile';
  }

  /// The single memory that best explains the current opinion.
  MemoryEntry? get strongestMemory {
    if (memory.isEmpty) return null;
    MemoryEntry best = memory.first;
    for (final entry in memory) {
      if (entry.delta.abs() > best.delta.abs()) best = entry;
    }
    return best;
  }

  void remember(MemoryEntry entry) {
    memory.add(entry);
    if (memory.length > 14) memory.removeRange(0, memory.length - 14);
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'birthYear': birthYear,
        'background': background,
        'partyId': partyId,
        'career': career,
        'rank': rank,
        'ambition': ambition,
        'goal': goal,
        'goalProgress': goalProgress,
        'secret': secret,
        'secretKnown': secretKnown,
        'circle': circle,
        'relation': relation,
        'homeWardId': homeWardId,
        'mood': mood,
        'fearKind': fearKind,
        'ambitionKind': ambitionKind,
        'planVerb': planVerb,
        'planTargetId': planTargetId,
        'planStep': planStep,
        'planSteps': planSteps,
        'secretIds': secretIds,
        'traitWeights': traitWeights,
        'power': power,
        'wealth': wealth,
        'health': health,
        'fame': fame,
        'opinion': opinion,
        'threat': threat,
        'traits': traits,
        'bonds': bonds,
        'family': family,
        'memory': memory.map((m) => m.toJson()).toList(),
        'lastActedTick': lastActedTick,
        'alive': alive,
        'retired': retired,
      };

  static Person fromJson(Map<String, Object?> json) => Person(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Unknown',
        birthYear: (json['birthYear'] as num?)?.toInt() ?? 1970,
        background: json['background'] as String? ?? 'Party staffer',
        partyId: json['partyId'] as String? ?? 'unity',
        career: json['career'] as String? ?? 'Organiser',
        rank: (json['rank'] as num?)?.toInt() ?? 0,
        ambition: json['ambition'] as String? ?? 'A seat of my own',
        goal: json['goal'] as String? ?? 'Build a base',
        goalProgress: (json['goalProgress'] as num?)?.toInt() ?? 0,
        secret: json['secret'] as String? ?? '',
        secretKnown: (json['secretKnown'] as num?)?.toInt() ?? 0,
        circle: json['circle'] as String? ?? 'politics',
        relation: json['relation'] as String? ?? 'colleague',
        homeWardId: json['homeWardId'] as String?,
        mood: (json['mood'] as num?)?.toInt() ?? 50,
        fearKind: json['fearKind'] as String? ?? 'disgrace',
        ambitionKind: json['ambitionKind'] as String? ?? 'power',
        planVerb: json['planVerb'] as String? ?? '',
        planTargetId: json['planTargetId'] as String?,
        planStep: (json['planStep'] as num?)?.toInt() ?? 0,
        planSteps: (json['planSteps'] as num?)?.toInt() ?? 0,
        secretIds: ((json['secretIds'] as List?) ?? const []).map((e) => e.toString()).toList(),
        traitWeights: ((json['traitWeights'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        power: (json['power'] as num?)?.toInt() ?? 30,
        wealth: (json['wealth'] as num?)?.toInt() ?? 20,
        health: (json['health'] as num?)?.toInt() ?? 80,
        fame: (json['fame'] as num?)?.toInt() ?? 10,
        opinion: (json['opinion'] as num?)?.toInt() ?? 0,
        threat: (json['threat'] as num?)?.toInt() ?? 20,
        traits: ((json['traits'] as List?) ?? const []).map((e) => e.toString()).toList(),
        bonds: ((json['bonds'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        family: ((json['family'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), v.toString())),
        memory: ((json['memory'] as List?) ?? const [])
            .map((e) => MemoryEntry.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastActedTick: (json['lastActedTick'] as num?)?.toInt() ?? 0,
        alive: json['alive'] as bool? ?? true,
        retired: json['retired'] as bool? ?? false,
      );
}

/// One line of gossip moving through the network.
class Gossip {
  final int year;
  final int week;
  final String text;

  /// Ids of the people who now believe it.
  final List<String> carriers;

  const Gossip({required this.year, required this.week, required this.text, required this.carriers});

  Map<String, Object?> toJson() => {
        'year': year,
        'week': week,
        'text': text,
        'carriers': carriers,
      };

  static Gossip fromJson(Map<String, Object?> json) => Gossip(
        year: (json['year'] as num?)?.toInt() ?? 0,
        week: (json['week'] as num?)?.toInt() ?? 0,
        text: json['text'] as String? ?? '',
        carriers: ((json['carriers'] as List?) ?? const []).map((e) => e.toString()).toList(),
      );
}

class PeopleState {
  List<Person> people;
  List<Gossip> gossip;

  /// How many people have been promoted, ruined, married or buried so far.
  int rises;
  int falls;
  int weddings;
  int deaths;

  PeopleState({
    List<Person>? people,
    List<Gossip>? gossip,
    this.rises = 0,
    this.falls = 0,
    this.weddings = 0,
    this.deaths = 0,
  })  : people = people ?? [],
        gossip = gossip ?? [];

  List<Person> get living => people.where((p) => p.alive).toList();

  Person? byId(String? id) {
    if (id == null) return null;
    for (final p in people) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Living people sorted by public power, the ones whose moves matter.
  List<Person> get movers {
    final list = living.where((p) => !p.retired).toList()
      ..sort((a, b) => b.power.compareTo(a.power));
    return list;
  }

  List<Person> get allies =>
      living.where((p) => p.opinion >= 35).toList()..sort((a, b) => b.opinion.compareTo(a.opinion));

  List<Person> get enemies =>
      living.where((p) => p.opinion <= -35).toList()..sort((a, b) => a.opinion.compareTo(b.opinion));

  Person? get greatestRival {
    if (living.isEmpty) return null;
    Person worst = living.first;
    for (final p in living) {
      if (p.opinion < worst.opinion) worst = p;
      if (p.opinion == worst.opinion && p.threat > worst.threat) worst = p;
    }
    return worst;
  }

  Person? get closestAlly {
    if (allies.isEmpty) return null;
    return allies.first;
  }

  /// Every bond worth drawing: alliance, feud, marriage.
  List<PersonBond> get web {
    final seen = <String>{};
    final out = <PersonBond>[];
    for (final person in living) {
      person.bonds.forEach((otherId, value) {
        final other = byId(otherId);
        if (other == null || !other.alive) return;
        final key = person.id.compareTo(otherId) < 0
            ? '${person.id}|$otherId'
            : '$otherId|${person.id}';
        if (!seen.add(key)) return;
        if (value >= 25) {
          out.add(PersonBond(person, other, value, 'alliance'));
        } else if (value <= -25) {
          out.add(PersonBond(person, other, value, 'feud'));
        }
      });
      person.family.forEach((otherId, kind) {
        final other = byId(otherId);
        if (other == null || !other.alive) return;
        final key = person.id.compareTo(otherId) < 0
            ? '${person.id}|$otherId'
            : '$otherId|${person.id}';
        if (!seen.add(key)) return;
        out.add(PersonBond(person, other, 100, kind));
      });
    }
    out.sort((a, b) => b.strength.compareTo(a.strength));
    return out;
  }

  /// Total number of living named people, used by the UI and tests.
  int get activeCount => movers.length;

  Map<String, Object?> toJson() => {
        'people': people.map((p) => p.toJson()).toList(),
        'gossip': gossip.map((g) => g.toJson()).toList(),
        'rises': rises,
        'falls': falls,
        'weddings': weddings,
        'deaths': deaths,
      };

  static PeopleState fromJson(Map<String, Object?> json) => PeopleState(
        people: ((json['people'] as List?) ?? const [])
            .map((e) => Person.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        gossip: ((json['gossip'] as List?) ?? const [])
            .map((e) => Gossip.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        rises: (json['rises'] as num?)?.toInt() ?? 0,
        falls: (json['falls'] as num?)?.toInt() ?? 0,
        weddings: (json['weddings'] as num?)?.toInt() ?? 0,
        deaths: (json['deaths'] as num?)?.toInt() ?? 0,
      );
}

class PersonBond {
  final Person a;
  final Person b;
  final int strength;
  final String kind;

  const PersonBond(this.a, this.b, this.strength, this.kind);

  String get label => switch (kind) {
        'alliance' => 'Alliance',
        'feud' => 'Feud',
        'spouse' => 'Married',
        'child' => 'Parent and child',
        'sibling' => 'Siblings',
        _ => 'Family',
      };
}
