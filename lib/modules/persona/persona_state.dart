/// The player's political ladder. Rank drives salary, access and what the
/// game lets you do.
enum Office {
  citizen,
  partyWorker,
  councillor,
  mayor,
  mp,
  minister,
  partyLeader,
  president,
}

extension OfficeInfo on Office {
  int get rank => index;

  String get title => switch (this) {
        Office.citizen => 'Private citizen',
        Office.partyWorker => 'Party worker',
        Office.councillor => 'Ward councillor',
        Office.mayor => 'Mayor',
        Office.mp => 'Member of Parliament',
        Office.minister => 'Minister',
        Office.partyLeader => 'Party leader',
        Office.president => 'President',
      };

  int get annualSalary => switch (this) {
        Office.citizen => 12000,
        Office.partyWorker => 24000,
        Office.councillor => 38000,
        Office.mayor => 72000,
        Office.mp => 88000,
        Office.minister => 128000,
        Office.partyLeader => 150000,
        Office.president => 210000,
      };

  int get weeklyAccess => switch (this) {
        Office.citizen => 0,
        Office.partyWorker => 2,
        Office.councillor => 4,
        Office.mayor => 6,
        Office.mp => 8,
        Office.minister => 12,
        Office.partyLeader => 14,
        Office.president => 18,
      };
}

/// Everything about the player as a person: body, reputation, money, skills and
/// the office they currently hold.
class PersonaState {
  String name;
  int birthYear;
  String gender;
  String background;
  String region;

  int charisma;
  int intellect;
  int integrity;
  int ruthlessness;
  int health;
  int mentalHealth;
  int stress;

  int cash;
  int assets;
  int fame;
  int notoriety;

  /// 0-100. Persistent criminal history; drives prosecution and press.
  int criminalRecord;

  /// Public approval of the player personally, 0-100.
  int approval;

  /// Political capital: spent on appointments, favours and pressure.
  int influence;

  Office office;
  int officeSinceYear;
  int termEndsYear;
  String? partyRole;

  bool alive;
  bool inPrison;
  int prisonReleaseWeek;
  bool retired;

  int skillPoints;
  Map<String, int> skills;
  List<String> traits;
  List<String> perks;

  PersonaState({
    required this.name,
    required this.birthYear,
    this.gender = 'other',
    this.background = 'Activist',
    this.region = 'Capital District',
    this.charisma = 45,
    this.intellect = 45,
    this.integrity = 50,
    this.ruthlessness = 35,
    this.health = 80,
    this.mentalHealth = 70,
    this.stress = 20,
    this.cash = 6000,
    this.assets = 0,
    this.fame = 5,
    this.notoriety = 0,
    this.criminalRecord = 0,
    this.approval = 35,
    this.influence = 10,
    this.office = Office.partyWorker,
    this.officeSinceYear = 1998,
    this.termEndsYear = 0,
    this.partyRole,
    this.alive = true,
    this.inPrison = false,
    this.prisonReleaseWeek = 0,
    this.retired = false,
    this.skillPoints = 2,
    Map<String, int>? skills,
    List<String>? traits,
    List<String>? perks,
  })  : skills = skills ?? {
          'oratory': 10,
          'fundraising': 10,
          'dealMaking': 10,
          'spin': 10,
          'fitness': 20,
          'charm': 20,
          'intellect': 20,
          'craft': 20,
          'street': 10,
          'faith': 10,
        },
        traits = traits ?? [],
        perks = perks ?? [];

  int age(int currentYear) => currentYear - birthYear;

  bool get isActive => alive && !retired;

  double get competence =>
      (intellect * 0.45 + charisma * 0.35 + integrity * 0.2).clamp(0, 100).toDouble() / 100;

  /// Effective stamina: stress and mental health reduce what the body can take.
  int get vitality => ((health * 0.7 + mentalHealth * 0.3) - stress * 0.35).clamp(0, 100).round();

  int skill(String key) => skills[key] ?? 0;

  /// Version 4 saves add the six life tracks. Older saves keep their political
  /// skills and gain the life tracks at their starting values.
  void ensureSkillTracks() {
    const defaults = {
      'fitness': 20,
      'charm': 20,
      'intellect': 20,
      'craft': 20,
      'street': 10,
      'faith': 10,
    };
    for (final entry in defaults.entries) {
      skills.putIfAbsent(entry.key, () => entry.value);
    }
  }

  int weeklySalary() => (office.annualSalary / 52).round();

  Map<String, Object?> toJson() => {
        'name': name,
        'birthYear': birthYear,
        'gender': gender,
        'background': background,
        'region': region,
        'charisma': charisma,
        'intellect': intellect,
        'integrity': integrity,
        'ruthlessness': ruthlessness,
        'health': health,
        'mentalHealth': mentalHealth,
        'stress': stress,
        'cash': cash,
        'assets': assets,
        'fame': fame,
        'notoriety': notoriety,
        'criminalRecord': criminalRecord,
        'approval': approval,
        'influence': influence,
        'office': office.name,
        'officeSinceYear': officeSinceYear,
        'termEndsYear': termEndsYear,
        'partyRole': partyRole,
        'alive': alive,
        'inPrison': inPrison,
        'prisonReleaseWeek': prisonReleaseWeek,
        'retired': retired,
        'skillPoints': skillPoints,
        'skills': skills,
        'traits': traits,
        'perks': perks,
      };

  static PersonaState fromJson(Map<String, Object?> json) => PersonaState(
        name: json['name'] as String? ?? 'Unknown',
        birthYear: (json['birthYear'] as num?)?.toInt() ?? 1975,
        gender: json['gender'] as String? ?? 'other',
        background: json['background'] as String? ?? 'Activist',
        region: json['region'] as String? ?? 'Capital District',
        charisma: (json['charisma'] as num?)?.toInt() ?? 45,
        intellect: (json['intellect'] as num?)?.toInt() ?? 45,
        integrity: (json['integrity'] as num?)?.toInt() ?? 50,
        ruthlessness: (json['ruthlessness'] as num?)?.toInt() ?? 35,
        health: (json['health'] as num?)?.toInt() ?? 80,
        mentalHealth: (json['mentalHealth'] as num?)?.toInt() ?? 70,
        stress: (json['stress'] as num?)?.toInt() ?? 20,
        cash: (json['cash'] as num?)?.toInt() ?? 6000,
        assets: (json['assets'] as num?)?.toInt() ?? 0,
        fame: (json['fame'] as num?)?.toInt() ?? 5,
        notoriety: (json['notoriety'] as num?)?.toInt() ?? 0,
        criminalRecord: (json['criminalRecord'] as num?)?.toInt() ?? 0,
        approval: (json['approval'] as num?)?.toInt() ?? 35,
        influence: (json['influence'] as num?)?.toInt() ?? 10,
        office: Office.values.firstWhere(
          (o) => o.name == json['office'],
          orElse: () => Office.partyWorker,
        ),
        officeSinceYear: (json['officeSinceYear'] as num?)?.toInt() ?? 1998,
        termEndsYear: (json['termEndsYear'] as num?)?.toInt() ?? 0,
        partyRole: json['partyRole'] as String?,
        alive: json['alive'] as bool? ?? true,
        inPrison: json['inPrison'] as bool? ?? false,
        prisonReleaseWeek: (json['prisonReleaseWeek'] as num?)?.toInt() ?? 0,
        retired: json['retired'] as bool? ?? false,
        skillPoints: (json['skillPoints'] as num?)?.toInt() ?? 0,
        skills: ((json['skills'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        traits: ((json['traits'] as List?) ?? const []).map((e) => e.toString()).toList(),
        perks: ((json['perks'] as List?) ?? const []).map((e) => e.toString()).toList(),
      );
}
