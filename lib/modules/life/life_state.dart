/// The stage of a life. Age bands drive which authored events can happen.
enum LifeStage { baby, child, teen, youngAdult, adult, middle, elder }

extension LifeStageInfo on LifeStage {
  String get label => switch (this) {
        LifeStage.baby => 'Baby',
        LifeStage.child => 'Child',
        LifeStage.teen => 'Teenager',
        LifeStage.youngAdult => 'Young adult',
        LifeStage.adult => 'Adult',
        LifeStage.middle => 'Middle age',
        LifeStage.elder => 'Elder',
      };

  static LifeStage fromAge(int age) {
    if (age < 3) return LifeStage.baby;
    if (age < 13) return LifeStage.child;
    if (age < 20) return LifeStage.teen;
    if (age < 30) return LifeStage.youngAdult;
    if (age < 45) return LifeStage.adult;
    if (age < 65) return LifeStage.middle;
    return LifeStage.elder;
  }
}

/// A person in the player's own life: a parent, sibling, partner, child or
/// friend. They age with the player and can die before the player does.
class LifePerson {
  final String id;
  String name;
  String relation;
  int birthYear;
  bool alive;
  int closeness;
  String job;
  List<String> traits;

  LifePerson({
    required this.id,
    required this.name,
    required this.relation,
    required this.birthYear,
    this.alive = true,
    this.closeness = 60,
    this.job = 'Unknown',
    List<String>? traits,
  }) : traits = traits ?? [];

  int age(int year) => year - birthYear;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'relation': relation,
        'birthYear': birthYear,
        'alive': alive,
        'closeness': closeness,
        'job': job,
        'traits': traits,
      };

  static LifePerson fromJson(Map<String, Object?> json) => LifePerson(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Someone',
        relation: json['relation'] as String? ?? 'friend',
        birthYear: (json['birthYear'] as num?)?.toInt() ?? 1970,
        alive: json['alive'] as bool? ?? true,
        closeness: (json['closeness'] as num?)?.toInt() ?? 60,
        job: json['job'] as String? ?? 'Unknown',
        traits: ((json['traits'] as List?) ?? const []).map((e) => e.toString()).toList(),
      );
}

class LifeLogEntry {
  final int year;
  final String text;
  final String kind;

  const LifeLogEntry({required this.year, required this.text, this.kind = 'event'});

  Map<String, Object?> toJson() => {'year': year, 'text': text, 'kind': kind};

  static LifeLogEntry fromJson(Map<String, Object?> json) => LifeLogEntry(
        year: (json['year'] as num?)?.toInt() ?? 0,
        text: json['text'] as String? ?? '',
        kind: json['kind'] as String? ?? 'event',
      );
}

/// The player's life outside the political ladder: body, mind, family, school,
/// work, home and money. Politics is one career inside it, not the whole game.
class LifeState {
  int birthYear;
  int health;
  int happiness;
  int smarts;
  int looks;
  int reputation;
  int debt;

  /// none, primary, secondary, college, university, trade.
  String education;
  int grades;

  String job;
  int salary;
  bool employed;
  int jobLevel;

  /// family home, rented flat, shared house, mortgage, house, care home.
  String home;

  List<String> hobbies;
  List<String> flags;
  List<String> seenEvents;
  List<LifePerson> people;
  List<LifeLogEntry> log;

  bool politicsStarted;
  int? politicsStartAge;
  bool married;
  String? partnerId;

  int? deathYear;
  String? deathCause;
  int lastEventYear;

  LifeState({
    required this.birthYear,
    this.health = 85,
    this.happiness = 70,
    this.smarts = 50,
    this.looks = 55,
    this.reputation = 50,
    this.debt = 0,
    this.education = 'none',
    this.grades = 50,
    this.job = 'None',
    this.salary = 0,
    this.employed = false,
    this.jobLevel = 0,
    this.home = 'family home',
    List<String>? hobbies,
    List<String>? flags,
    List<String>? seenEvents,
    List<LifePerson>? people,
    List<LifeLogEntry>? log,
    this.politicsStarted = false,
    this.politicsStartAge,
    this.married = false,
    this.partnerId,
    this.deathYear,
    this.deathCause,
    this.lastEventYear = -1,
  })  : hobbies = hobbies ?? [],
        flags = flags ?? [],
        seenEvents = seenEvents ?? [],
        people = people ?? [],
        log = log ?? [];

  bool get alive => deathYear == null;

  int age(int year) => year - birthYear;

  LifeStage stage(int year) => LifeStageInfo.fromAge(age(year));

  List<LifePerson> get parents =>
      people.where((p) => p.relation == 'mother' || p.relation == 'father').toList();

  List<LifePerson> get siblings => people.where((p) => p.relation == 'sibling').toList();

  List<LifePerson> get children => people.where((p) => p.relation == 'child').toList();

  List<LifePerson> get friends => people.where((p) => p.relation == 'friend').toList();

  LifePerson? get partner {
    if (partnerId == null) return null;
    for (final person in people) {
      if (person.id == partnerId) return person;
    }
    return null;
  }

  LifePerson? byId(String id) {
    for (final person in people) {
      if (person.id == id) return person;
    }
    return null;
  }

  /// Situation tags used by authored events to pick what fits this life.
  Set<String> tags(int year, {required int cash, required int fame, required int notoriety, required int criminal, required String region}) {
    final out = <String>{stage(year).name};
    final a = age(year);
    if (cash < 3000) out.add('poor');
    if (cash > 120000) out.add('rich');
    if (debt > 0) out.add('debt');
    if (married) out.add('married');
    if (!married && a >= 20) out.add('single');
    if (children.isNotEmpty) out.add('parent');
    if (a < 13) out.add('child');
    if (a >= 13 && a < 20) out.add('teen');
    if (education == 'university' || education == 'college') out.add('educated');
    if (education == 'none' && a >= 6 && a < 18) out.add('school');
    if (employed) out.add('working');
    if (!employed && a >= 18 && a < 65) out.add('unemployed');
    if (fame > 45) out.add('famous');
    if (notoriety > 40 || criminal > 20) out.add('criminal');
    if (health < 40) out.add('sick');
    if (health >= 70) out.add('healthy');
    if (politicsStarted) out.add('politics');
    if (region == 'Rural Heartland' || region == 'Border Province') {
      out.add('rural');
    } else {
      out.add('urban');
    }
    if (a >= 65) out.add('retired');
    return out;
  }

  void addLog(int year, String text, {String kind = 'event'}) {
    log.add(LifeLogEntry(year: year, text: text, kind: kind));
    if (log.length > 160) log.removeRange(0, log.length - 160);
  }

  Map<String, Object?> toJson() => {
        'birthYear': birthYear,
        'health': health,
        'happiness': happiness,
        'smarts': smarts,
        'looks': looks,
        'reputation': reputation,
        'debt': debt,
        'education': education,
        'grades': grades,
        'job': job,
        'salary': salary,
        'employed': employed,
        'jobLevel': jobLevel,
        'home': home,
        'hobbies': hobbies,
        'flags': flags,
        'seenEvents': seenEvents,
        'people': people.map((p) => p.toJson()).toList(),
        'log': log.map((l) => l.toJson()).toList(),
        'politicsStarted': politicsStarted,
        'politicsStartAge': politicsStartAge,
        'married': married,
        'partnerId': partnerId,
        'deathYear': deathYear,
        'deathCause': deathCause,
        'lastEventYear': lastEventYear,
      };

  static LifeState fromJson(Map<String, Object?> json) => LifeState(
        birthYear: (json['birthYear'] as num?)?.toInt() ?? 1976,
        health: (json['health'] as num?)?.toInt() ?? 85,
        happiness: (json['happiness'] as num?)?.toInt() ?? 70,
        smarts: (json['smarts'] as num?)?.toInt() ?? 50,
        looks: (json['looks'] as num?)?.toInt() ?? 55,
        reputation: (json['reputation'] as num?)?.toInt() ?? 50,
        debt: (json['debt'] as num?)?.toInt() ?? 0,
        education: json['education'] as String? ?? 'none',
        grades: (json['grades'] as num?)?.toInt() ?? 50,
        job: json['job'] as String? ?? 'None',
        salary: (json['salary'] as num?)?.toInt() ?? 0,
        employed: json['employed'] as bool? ?? false,
        jobLevel: (json['jobLevel'] as num?)?.toInt() ?? 0,
        home: json['home'] as String? ?? 'family home',
        hobbies: ((json['hobbies'] as List?) ?? const []).map((e) => e.toString()).toList(),
        flags: ((json['flags'] as List?) ?? const []).map((e) => e.toString()).toList(),
        seenEvents:
            ((json['seenEvents'] as List?) ?? const []).map((e) => e.toString()).toList(),
        people: ((json['people'] as List?) ?? const [])
            .map((e) => LifePerson.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        log: ((json['log'] as List?) ?? const [])
            .map((e) => LifeLogEntry.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        politicsStarted: json['politicsStarted'] as bool? ?? false,
        politicsStartAge: (json['politicsStartAge'] as num?)?.toInt(),
        married: json['married'] as bool? ?? false,
        partnerId: json['partnerId'] as String?,
        deathYear: (json['deathYear'] as num?)?.toInt(),
        deathCause: json['deathCause'] as String?,
        lastEventYear: (json['lastEventYear'] as num?)?.toInt() ?? -1,
      );
}
