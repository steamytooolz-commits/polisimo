/// A national condition that changes the weather of a life.
///
/// Conditions are not flavour. They alter which events fit, how a crime
/// resolves and what a district feels like. They live outside the economy so a
/// recession can also be a housing crisis, a strike or a crime wave.
class Condition {
  final String id;
  final String kind;
  final String title;
  final String text;
  int severity;
  int weeksLeft;
  int startedYear;
  String? districtId;
  bool active;

  Condition({
    required this.id,
    required this.kind,
    required this.title,
    required this.text,
    this.severity = 2,
    this.weeksLeft = 26,
    required this.startedYear,
    this.districtId,
    this.active = true,
  });

  String get label => switch (kind) {
        'recession' => 'Recession',
        'boom' => 'Boom',
        'housing' => 'Housing crisis',
        'strike' => 'Strike',
        'unrest' => 'Unrest',
        'epidemic' => 'Epidemic',
        'crimeWave' => 'Crime wave',
        'blackout' => 'Blackouts',
        'flood' => 'Flooding',
        'warScare' => 'War scare',
        _ => 'Hard times',
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'kind': kind,
        'title': title,
        'text': text,
        'severity': severity,
        'weeksLeft': weeksLeft,
        'startedYear': startedYear,
        'districtId': districtId,
        'active': active,
      };

  static Condition fromJson(Map<String, Object?> json) => Condition(
        id: json['id'] as String? ?? '',
        kind: json['kind'] as String? ?? 'recession',
        title: json['title'] as String? ?? 'Hard times',
        text: json['text'] as String? ?? '',
        severity: (json['severity'] as num?)?.toInt() ?? 2,
        weeksLeft: (json['weeksLeft'] as num?)?.toInt() ?? 0,
        startedYear: (json['startedYear'] as num?)?.toInt() ?? 0,
        districtId: json['districtId'] as String?,
        active: json['active'] as bool? ?? true,
      );
}

class ConditionsState {
  List<Condition> conditions;
  int lastSpawnYear;

  ConditionsState({List<Condition>? conditions, this.lastSpawnYear = 0})
      : conditions = conditions ?? [];

  List<Condition> get active => conditions.where((c) => c.active && c.weeksLeft > 0).toList();

  bool has(String kind) => active.any((c) => c.kind == kind);

  int severityOf(String kind) {
    for (final c in active) {
      if (c.kind == kind) return c.severity;
    }
    return 0;
  }

  /// Tags the life event picker can use, on top of the life's own tags.
  Set<String> get tags => {
        for (final c in active) c.kind,
        if (has('recession') || has('housing')) 'poor',
        if (has('boom')) 'rich',
      };

  Condition? get headline => active.isEmpty ? null : active.first;

  Map<String, Object?> toJson() => {
        'conditions': conditions.map((c) => c.toJson()).toList(),
        'lastSpawnYear': lastSpawnYear,
      };

  static ConditionsState fromJson(Map<String, Object?> json) => ConditionsState(
        conditions: ((json['conditions'] as List?) ?? const [])
            .map((e) => Condition.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastSpawnYear: (json['lastSpawnYear'] as num?)?.toInt() ?? 0,
      );
}
