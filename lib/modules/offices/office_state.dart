/// A seat at the cabinet table, held by someone the player appointed or
/// defeated.
class CabinetPost {
  final String id;
  String title;
  String holderName;
  String partyId;
  int competence;
  int loyalty;

  CabinetPost({
    required this.id,
    required this.title,
    required this.holderName,
    this.partyId = 'unity',
    this.competence = 50,
    this.loyalty = 50,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'holderName': holderName,
        'partyId': partyId,
        'competence': competence,
        'loyalty': loyalty,
      };

  static CabinetPost fromJson(Map<String, Object?> json) => CabinetPost(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Minister',
        holderName: json['holderName'] as String? ?? 'Vacant',
        partyId: json['partyId'] as String? ?? 'unity',
        competence: (json['competence'] as num?)?.toInt() ?? 50,
        loyalty: (json['loyalty'] as num?)?.toInt() ?? 50,
      );
}

/// Everything that is specific to the office the player holds.
///
/// The ladder is not a skin. A mayor runs services and a budget, an MP runs
/// casework and local favours, a minister runs a department with targets and
/// blame, a leader runs factions and whips, a president runs cabinet, crises
/// and the country.
class OfficeState {
  String office;
  int weeksInOffice;

  // Mayor
  int cityBudget;
  int reserves;
  Map<String, int> services;

  // MP
  int caseworkOpen;
  int caseworkClosed;
  int favoursDone;
  int neglect;

  // Minister
  String departmentName;
  int deptTarget;
  int deptProgress;
  int staff;
  int blame;

  // Leader
  int spillRisk;
  int whipsUsed;

  // President
  List<CabinetPost> cabinet;
  List<String> crises;
  int crisisHandled;

  bool coalitionGovernment;
  String? coalitionPartnerId;
  int approvalLocal;

  OfficeState({
    this.office = 'partyWorker',
    this.weeksInOffice = 0,
    this.cityBudget = 100,
    this.reserves = 40,
    Map<String, int>? services,
    this.caseworkOpen = 0,
    this.caseworkClosed = 0,
    this.favoursDone = 0,
    this.neglect = 0,
    this.departmentName = 'Department of Transport',
    this.deptTarget = 60,
    this.deptProgress = 0,
    this.staff = 4,
    this.blame = 0,
    this.spillRisk = 0,
    this.whipsUsed = 0,
    List<CabinetPost>? cabinet,
    List<String>? crises,
    this.crisisHandled = 0,
    this.coalitionGovernment = false,
    this.coalitionPartnerId,
    this.approvalLocal = 45,
  })  : services = services ?? {'Roads': 50, 'Housing': 45, 'Safety': 55, 'Parks': 50},
        cabinet = cabinet ?? [],
        crises = crises ?? [];

  Map<String, Object?> toJson() => {
        'office': office,
        'weeksInOffice': weeksInOffice,
        'cityBudget': cityBudget,
        'reserves': reserves,
        'services': services,
        'caseworkOpen': caseworkOpen,
        'caseworkClosed': caseworkClosed,
        'favoursDone': favoursDone,
        'neglect': neglect,
        'departmentName': departmentName,
        'deptTarget': deptTarget,
        'deptProgress': deptProgress,
        'staff': staff,
        'blame': blame,
        'spillRisk': spillRisk,
        'whipsUsed': whipsUsed,
        'cabinet': cabinet.map((c) => c.toJson()).toList(),
        'crises': crises,
        'crisisHandled': crisisHandled,
        'coalitionGovernment': coalitionGovernment,
        'coalitionPartnerId': coalitionPartnerId,
        'approvalLocal': approvalLocal,
      };

  static OfficeState fromJson(Map<String, Object?> json) => OfficeState(
        office: json['office'] as String? ?? 'partyWorker',
        weeksInOffice: (json['weeksInOffice'] as num?)?.toInt() ?? 0,
        cityBudget: (json['cityBudget'] as num?)?.toInt() ?? 100,
        reserves: (json['reserves'] as num?)?.toInt() ?? 40,
        services: ((json['services'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        caseworkOpen: (json['caseworkOpen'] as num?)?.toInt() ?? 0,
        caseworkClosed: (json['caseworkClosed'] as num?)?.toInt() ?? 0,
        favoursDone: (json['favoursDone'] as num?)?.toInt() ?? 0,
        neglect: (json['neglect'] as num?)?.toInt() ?? 0,
        departmentName: json['departmentName'] as String? ?? 'Department of Transport',
        deptTarget: (json['deptTarget'] as num?)?.toInt() ?? 60,
        deptProgress: (json['deptProgress'] as num?)?.toInt() ?? 0,
        staff: (json['staff'] as num?)?.toInt() ?? 4,
        blame: (json['blame'] as num?)?.toInt() ?? 0,
        spillRisk: (json['spillRisk'] as num?)?.toInt() ?? 0,
        whipsUsed: (json['whipsUsed'] as num?)?.toInt() ?? 0,
        cabinet: ((json['cabinet'] as List?) ?? const [])
            .map((e) => CabinetPost.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        crises: ((json['crises'] as List?) ?? const []).map((e) => e.toString()).toList(),
        crisisHandled: (json['crisisHandled'] as num?)?.toInt() ?? 0,
        coalitionGovernment: json['coalitionGovernment'] as bool? ?? false,
        coalitionPartnerId: json['coalitionPartnerId'] as String?,
        approvalLocal: (json['approvalLocal'] as num?)?.toInt() ?? 45,
      );

  int get servicesAverage {
    if (services.isEmpty) return 0;
    return (services.values.fold(0, (a, b) => a + b) / services.length).round();
  }

  /// One number that tells the player how the city is doing.
  String get serviceVerdict {
    final average = servicesAverage;
    if (average >= 65) return 'The city is working.';
    if (average >= 50) return 'Holding together.';
    if (average >= 35) return 'Things are slipping.';
    return 'The bins have not been collected in a month.';
  }
}

/// One rung of the ladder, with its requirements written out for the UI.
class OfficeRung {
  final String id;
  final String title;
  final String requirement;
  final String unique;
  final bool met;

  const OfficeRung(this.id, this.title, this.requirement, this.unique, this.met);
}
