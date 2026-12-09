class Bill {
  final String id;
  String title;
  String summary;
  String sponsor;

  /// Named person who put the bill forward, when it was not the government.
  String? sponsorPersonId;
  String category;

  /// Policy levers the bill pulls when it passes.
  Map<String, int> effects;

  /// Ideology deltas, used to work out who supports it.
  Map<String, int> ideologyLoad;
  List<String> clauses;

  /// Clause text -> person id who owns (or buried) it in committee.
  Map<String, String> clauseOwners;

  /// Clauses a hostile minister buried before the vote.
  List<String> buriedClauses;

  /// personId -> 'for' or 'against'. The whipping ledger shown on the bill.
  Map<String, String> whips;

  String stage;
  int support;
  int opposition;
  int? playerVote;
  bool passed;
  bool failed;
  int introducedTick;
  int? votedTick;

  Bill({
    required this.id,
    required this.title,
    required this.summary,
    required this.sponsor,
    required this.category,
    Map<String, int>? effects,
    Map<String, int>? ideologyLoad,
    List<String>? clauses,
    this.sponsorPersonId,
    Map<String, String>? clauseOwners,
    List<String>? buriedClauses,
    Map<String, String>? whips,
    this.stage = 'proposed',
    this.support = 0,
    this.opposition = 0,
    this.playerVote,
    this.passed = false,
    this.failed = false,
    this.introducedTick = 0,
    this.votedTick,
  })  : effects = effects ?? {},
        ideologyLoad = ideologyLoad ?? {},
        clauses = clauses ?? [],
        clauseOwners = clauseOwners ?? {},
        buriedClauses = buriedClauses ?? [],
        whips = whips ?? {};

  bool get resolved => passed || failed;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'sponsor': sponsor,
        'sponsorPersonId': sponsorPersonId,
        'category': category,
        'effects': effects,
        'ideologyLoad': ideologyLoad,
        'clauses': clauses,
        'clauseOwners': clauseOwners,
        'buriedClauses': buriedClauses,
        'whips': whips,
        'stage': stage,
        'support': support,
        'opposition': opposition,
        'playerVote': playerVote,
        'passed': passed,
        'failed': failed,
        'introducedTick': introducedTick,
        'votedTick': votedTick,
      };

  static Bill fromJson(Map<String, Object?> json) {
    Map<String, int> ints(Object? v) => v is Map
        ? v.map((k, value) => MapEntry(k.toString(), (value as num).toInt()))
        : <String, int>{};
    return Bill(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Bill',
      summary: json['summary'] as String? ?? '',
      sponsor: json['sponsor'] as String? ?? 'Government',
      sponsorPersonId: json['sponsorPersonId'] as String?,
      category: json['category'] as String? ?? 'general',
      effects: ints(json['effects']),
      ideologyLoad: ints(json['ideologyLoad']),
      clauses: ((json['clauses'] as List?) ?? const []).map((e) => e.toString()).toList(),
      clauseOwners: ((json['clauseOwners'] as Map?) ?? const {})
          .map((k, v) => MapEntry(k.toString(), v.toString())),
      buriedClauses: ((json['buriedClauses'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      whips: ((json['whips'] as Map?) ?? const {})
          .map((k, v) => MapEntry(k.toString(), v.toString())),
      stage: json['stage'] as String? ?? 'proposed',
      support: (json['support'] as num?)?.toInt() ?? 0,
      opposition: (json['opposition'] as num?)?.toInt() ?? 0,
      playerVote: (json['playerVote'] as num?)?.toInt(),
      passed: json['passed'] as bool? ?? false,
      failed: json['failed'] as bool? ?? false,
      introducedTick: (json['introducedTick'] as num?)?.toInt() ?? 0,
      votedTick: (json['votedTick'] as num?)?.toInt(),
    );
  }
}

class LegislatureState {
  List<Bill> bills;
  int totalSeats;
  Map<String, int> partySeats;
  List<String> activeLaws;
  int gridlock;
  int billsPassed;
  int billsBlocked;
  bool inSession;

  LegislatureState({
    List<Bill>? bills,
    this.totalSeats = 300,
    Map<String, int>? partySeats,
    List<String>? activeLaws,
    this.gridlock = 30,
    this.billsPassed = 0,
    this.billsBlocked = 0,
    this.inSession = true,
  })  : bills = bills ?? [],
        partySeats = partySeats ?? {},
        activeLaws = activeLaws ?? [];

  List<Bill> get pending => bills.where((b) => !b.resolved).toList();

  Map<String, Object?> toJson() => {
        'bills': bills.map((b) => b.toJson()).toList(),
        'totalSeats': totalSeats,
        'partySeats': partySeats,
        'activeLaws': activeLaws,
        'gridlock': gridlock,
        'billsPassed': billsPassed,
        'billsBlocked': billsBlocked,
        'inSession': inSession,
      };

  static LegislatureState fromJson(Map<String, Object?> json) => LegislatureState(
        bills: ((json['bills'] as List?) ?? const [])
            .map((e) => Bill.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        totalSeats: (json['totalSeats'] as num?)?.toInt() ?? 300,
        partySeats: ((json['partySeats'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        activeLaws:
            ((json['activeLaws'] as List?) ?? const []).map((e) => e.toString()).toList(),
        gridlock: (json['gridlock'] as num?)?.toInt() ?? 30,
        billsPassed: (json['billsPassed'] as num?)?.toInt() ?? 0,
        billsBlocked: (json['billsBlocked'] as num?)?.toInt() ?? 0,
        inSession: json['inSession'] as bool? ?? true,
      );
}
