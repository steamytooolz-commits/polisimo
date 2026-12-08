class Crisis {
  final String id;
  String title;
  String kind;
  int severity;
  int tickStarted;
  bool resolved;

  Crisis({
    required this.id,
    required this.title,
    required this.kind,
    required this.severity,
    required this.tickStarted,
    this.resolved = false,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'kind': kind,
        'severity': severity,
        'tickStarted': tickStarted,
        'resolved': resolved,
      };

  static Crisis fromJson(Map<String, Object?> json) => Crisis(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Crisis',
        kind: json['kind'] as String? ?? 'unrest',
        severity: (json['severity'] as num?)?.toInt() ?? 20,
        tickStarted: (json['tickStarted'] as num?)?.toInt() ?? 0,
        resolved: json['resolved'] as bool? ?? false,
      );
}

class SecurityState {
  int unrest;
  int publicSafety;
  int terrorThreat;
  int assassinationRisk;
  int coupRisk;
  List<Crisis> crises;
  int survivedAttempts;

  SecurityState({
    this.unrest = 12,
    this.publicSafety = 65,
    this.terrorThreat = 10,
    this.assassinationRisk = 2,
    this.coupRisk = 2,
    List<Crisis>? crises,
    this.survivedAttempts = 0,
  }) : crises = crises ?? [];

  List<Crisis> get active => crises.where((c) => !c.resolved).toList();

  Map<String, Object?> toJson() => {
        'unrest': unrest,
        'publicSafety': publicSafety,
        'terrorThreat': terrorThreat,
        'assassinationRisk': assassinationRisk,
        'coupRisk': coupRisk,
        'crises': crises.map((c) => c.toJson()).toList(),
        'survivedAttempts': survivedAttempts,
      };

  static SecurityState fromJson(Map<String, Object?> json) => SecurityState(
        unrest: (json['unrest'] as num?)?.toInt() ?? 12,
        publicSafety: (json['publicSafety'] as num?)?.toInt() ?? 65,
        terrorThreat: (json['terrorThreat'] as num?)?.toInt() ?? 10,
        assassinationRisk: (json['assassinationRisk'] as num?)?.toInt() ?? 2,
        coupRisk: (json['coupRisk'] as num?)?.toInt() ?? 2,
        crises: ((json['crises'] as List?) ?? const [])
            .map((e) => Crisis.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        survivedAttempts: (json['survivedAttempts'] as num?)?.toInt() ?? 0,
      );
}
