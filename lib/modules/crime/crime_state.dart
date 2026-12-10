/// A job on the board. Real work, real risk, a district that remembers.
class CrimeJob {
  final String id;
  final String name;
  final String kind;
  final String districtId;
  final String description;
  final int payout;
  final int risk;
  final String requirement;
  final int skill;

  const CrimeJob({
    required this.id,
    required this.name,
    required this.kind,
    required this.districtId,
    required this.description,
    required this.payout,
    required this.risk,
    this.requirement = 'streetwise',
    this.skill = 0,
  });
}

/// A plan in preparation. The player chooses the crew; the crew has its own
/// loyalty and competence, and both matter when the week comes.
class CrimePlan {
  final String jobId;
  final String jobName;
  final String districtId;
  final String approach;
  final List<String> crewIds;
  int weeksLeft;
  int preparation;
  bool ready;

  CrimePlan({
    required this.jobId,
    required this.jobName,
    required this.districtId,
    required this.approach,
    List<String>? crewIds,
    this.weeksLeft = 2,
    this.preparation = 0,
    this.ready = false,
  }) : crewIds = crewIds ?? [];

  Map<String, Object?> toJson() => {
        'jobId': jobId,
        'jobName': jobName,
        'districtId': districtId,
        'approach': approach,
        'crewIds': crewIds,
        'weeksLeft': weeksLeft,
        'preparation': preparation,
        'ready': ready,
      };

  static CrimePlan fromJson(Map<String, Object?> json) => CrimePlan(
        jobId: json['jobId'] as String? ?? '',
        jobName: json['jobName'] as String? ?? 'A job',
        districtId: json['districtId'] as String? ?? '',
        approach: json['approach'] as String? ?? 'quiet',
        crewIds: ((json['crewIds'] as List?) ?? const []).map((e) => e.toString()).toList(),
        weeksLeft: (json['weeksLeft'] as num?)?.toInt() ?? 0,
        preparation: (json['preparation'] as num?)?.toInt() ?? 0,
        ready: json['ready'] as bool? ?? false,
      );
}

/// A case building against the player. It does not appear as one card: the
/// evidence grows, a named detective works it, and the trial comes later.
class CrimeCase {
  final String id;
  final String title;
  final String detectiveId;
  int evidence;
  int weeksOpen;
  int stage; // 0 quiet, 1 questions, 2 charge, 3 trial
  String lawyer;
  bool resolved;
  String? outcome;

  CrimeCase({
    required this.id,
    required this.title,
    required this.detectiveId,
    this.evidence = 20,
    this.weeksOpen = 0,
    this.stage = 1,
    this.lawyer = 'none',
    this.resolved = false,
    this.outcome,
  });

  String get stageLabel => switch (stage) {
        0 => 'Quiet',
        1 => 'Questions asked',
        2 => 'Charge sheet',
        _ => 'Trial',
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'detectiveId': detectiveId,
        'evidence': evidence,
        'weeksOpen': weeksOpen,
        'stage': stage,
        'lawyer': lawyer,
        'resolved': resolved,
        'outcome': outcome,
      };

  static CrimeCase fromJson(Map<String, Object?> json) => CrimeCase(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'A case',
        detectiveId: json['detectiveId'] as String? ?? '',
        evidence: (json['evidence'] as num?)?.toInt() ?? 20,
        weeksOpen: (json['weeksOpen'] as num?)?.toInt() ?? 0,
        stage: (json['stage'] as num?)?.toInt() ?? 1,
        lawyer: json['lawyer'] as String? ?? 'none',
        resolved: json['resolved'] as bool? ?? false,
        outcome: json['outcome'] as String?,
      );
}

class CrimeState {
  CrimePlan? plan;
  CrimeCase? caseFile;
  int jobsDone;
  int arrests;
  int convictions;
  int heat;
  int laundered;
  List<String> history;

  CrimeState({
    this.plan,
    this.caseFile,
    this.jobsDone = 0,
    this.arrests = 0,
    this.convictions = 0,
    this.heat = 0,
    this.laundered = 0,
    List<String>? history,
  }) : history = history ?? [];

  bool get inTrouble => caseFile != null && !caseFile!.resolved;

  Map<String, Object?> toJson() => {
        'plan': plan?.toJson(),
        'caseFile': caseFile?.toJson(),
        'jobsDone': jobsDone,
        'arrests': arrests,
        'convictions': convictions,
        'heat': heat,
        'laundered': laundered,
        'history': history,
      };

  static CrimeState fromJson(Map<String, Object?> json) => CrimeState(
        plan: json['plan'] is Map
            ? CrimePlan.fromJson(Map<String, Object?>.from(json['plan'] as Map))
            : null,
        caseFile: json['caseFile'] is Map
            ? CrimeCase.fromJson(Map<String, Object?>.from(json['caseFile'] as Map))
            : null,
        jobsDone: (json['jobsDone'] as num?)?.toInt() ?? 0,
        arrests: (json['arrests'] as num?)?.toInt() ?? 0,
        convictions: (json['convictions'] as num?)?.toInt() ?? 0,
        heat: (json['heat'] as num?)?.toInt() ?? 0,
        laundered: (json['laundered'] as num?)?.toInt() ?? 0,
        history: ((json['history'] as List?) ?? const []).map((e) => e.toString()).toList(),
      );
}
