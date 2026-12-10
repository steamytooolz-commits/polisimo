/// One person in the organisation. They have a rank, a debt to the player and
/// an ambition that may outgrow the debt.
class SyndicateMember {
  final String personId;
  String role;
  int loyalty;
  int ambition;
  int debt;
  bool alive;

  SyndicateMember({
    required this.personId,
    this.role = 'runner',
    this.loyalty = 55,
    this.ambition = 30,
    this.debt = 0,
    this.alive = true,
  });

  Map<String, Object?> toJson() => {
        'personId': personId,
        'role': role,
        'loyalty': loyalty,
        'ambition': ambition,
        'debt': debt,
        'alive': alive,
      };

  static SyndicateMember fromJson(Map<String, Object?> json) => SyndicateMember(
        personId: json['personId'] as String? ?? '',
        role: json['role'] as String? ?? 'runner',
        loyalty: (json['loyalty'] as num?)?.toInt() ?? 55,
        ambition: (json['ambition'] as num?)?.toInt() ?? 30,
        debt: (json['debt'] as num?)?.toInt() ?? 0,
        alive: json['alive'] as bool? ?? true,
      );
}

/// The organisation: a name, a ladder, territory, money and the police.
class SyndicateState {
  bool joined;
  String name;
  String bossId;
  int rank; // 1 runner, 2 soldier, 3 lieutenant, 4 boss
  int income;
  int policePressure;
  bool atWar;
  String? warWith;
  List<String> territory; // district ids
  List<SyndicateMember> members;
  List<String> history;
  int weeksActive;

  /// The police path for a player who never joined. 0 means no statement,
  /// 3 means enough evidence to take the crew down.
  int policeAid;
  bool reportFiled;
  bool rewardReady;
  bool rewardPaid;

  SyndicateState({
    this.joined = false,
    this.name = 'The Kestrel crew',
    this.bossId = '',
    this.rank = 0,
    this.income = 0,
    this.policePressure = 10,
    this.atWar = false,
    this.warWith,
    List<String>? territory,
    List<SyndicateMember>? members,
    List<String>? history,
    this.weeksActive = 0,
    this.policeAid = 0,
    this.reportFiled = false,
    this.rewardReady = false,
    this.rewardPaid = false,
  })  : territory = territory ?? [],
        members = members ?? [],
        history = history ?? [];

  String get rankLabel => switch (rank) {
        1 => 'Runner',
        2 => 'Soldier',
        3 => 'Lieutenant',
        4 => 'Boss',
        _ => 'Outsider',
      };

  List<SyndicateMember> get living => members.where((m) => m.alive).toList();

  int get loyaltyAverage {
    if (living.isEmpty) return 0;
    return (living.map((m) => m.loyalty).reduce((a, b) => a + b) / living.length).round();
  }

  Map<String, Object?> toJson() => {
        'joined': joined,
        'name': name,
        'bossId': bossId,
        'rank': rank,
        'income': income,
        'policePressure': policePressure,
        'atWar': atWar,
        'warWith': warWith,
        'territory': territory,
        'members': members.map((m) => m.toJson()).toList(),
        'history': history,
        'weeksActive': weeksActive,
        'policeAid': policeAid,
        'reportFiled': reportFiled,
        'rewardReady': rewardReady,
        'rewardPaid': rewardPaid,
      };

  static SyndicateState fromJson(Map<String, Object?> json) => SyndicateState(
        joined: json['joined'] as bool? ?? false,
        name: json['name'] as String? ?? 'The Kestrel crew',
        bossId: json['bossId'] as String? ?? '',
        rank: (json['rank'] as num?)?.toInt() ?? 0,
        income: (json['income'] as num?)?.toInt() ?? 0,
        policePressure: (json['policePressure'] as num?)?.toInt() ?? 10,
        atWar: json['atWar'] as bool? ?? false,
        warWith: json['warWith'] as String?,
        territory: ((json['territory'] as List?) ?? const []).map((e) => e.toString()).toList(),
        members: ((json['members'] as List?) ?? const [])
            .map((e) => SyndicateMember.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        history: ((json['history'] as List?) ?? const []).map((e) => e.toString()).toList(),
        weeksActive: (json['weeksActive'] as num?)?.toInt() ?? 0,
        policeAid: (json['policeAid'] as num?)?.toInt() ?? 0,
        reportFiled: json['reportFiled'] as bool? ?? false,
        rewardReady: json['rewardReady'] as bool? ?? false,
        rewardPaid: json['rewardPaid'] as bool? ?? false,
      );
}
