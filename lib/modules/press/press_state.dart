/// One headline from the long record of the player's career.
class PressItem {
  final int year;
  final int week;
  final String outlet;
  final String headline;
  final String tag;

  /// -100 hostile, 0 neutral, +100 adoring.
  final int tone;

  const PressItem({
    required this.year,
    required this.week,
    required this.outlet,
    required this.headline,
    required this.tag,
    required this.tone,
  });

  bool get positive => tone >= 25;

  bool get negative => tone <= -25;

  Map<String, Object?> toJson() => {
        'year': year,
        'week': week,
        'outlet': outlet,
        'headline': headline,
        'tag': tag,
        'tone': tone,
      };

  static PressItem fromJson(Map<String, Object?> json) => PressItem(
        year: (json['year'] as num?)?.toInt() ?? 0,
        week: (json['week'] as num?)?.toInt() ?? 0,
        outlet: json['outlet'] as String? ?? 'The Wire',
        headline: json['headline'] as String? ?? '',
        tag: json['tag'] as String? ?? 'career',
        tone: (json['tone'] as num?)?.toInt() ?? 0,
      );
}

/// A scandal that builds over several weeks and then pays off.
class ScandalArc {
  String title;
  int stage; // 0 quiet, 1 questions, 2 allegations, 3 hearing, 4 payoff
  int weeksOpen;
  int severity;
  bool resolved;
  String? payoff;

  ScandalArc({
    required this.title,
    this.stage = 1,
    this.weeksOpen = 0,
    this.severity = 10,
    this.resolved = false,
    this.payoff,
  });

  String get stageLabel => switch (stage) {
        0 => 'A rumour',
        1 => 'Questions asked',
        2 => 'Allegations published',
        3 => 'Committee hearing',
        _ => 'The verdict',
      };

  Map<String, Object?> toJson() => {
        'title': title,
        'stage': stage,
        'weeksOpen': weeksOpen,
        'severity': severity,
        'resolved': resolved,
        'payoff': payoff,
      };

  static ScandalArc fromJson(Map<String, Object?> json) => ScandalArc(
        title: json['title'] as String? ?? 'A scandal',
        stage: (json['stage'] as num?)?.toInt() ?? 1,
        weeksOpen: (json['weeksOpen'] as num?)?.toInt() ?? 0,
        severity: (json['severity'] as num?)?.toInt() ?? 10,
        resolved: json['resolved'] as bool? ?? false,
        payoff: json['payoff'] as String?,
      );
}

class PressState {
  List<PressItem> archive;
  ScandalArc? arc;
  int arcsCompleted;
  int lastHeadlineTick;

  /// A memoir written by your greatest rival, assembled at the end of the run.
  String? memoirTitle;
  String? memoirAuthor;
  List<String> memoir;

  /// The obituary the record produces, independent of the epitaph.
  String? obituary;

  PressState({
    List<PressItem>? archive,
    this.arc,
    this.arcsCompleted = 0,
    this.lastHeadlineTick = 0,
    this.memoirTitle,
    this.memoirAuthor,
    List<String>? memoir,
    this.obituary,
  })  : archive = archive ?? [],
        memoir = memoir ?? [];

  /// Headlines newest first.
  List<PressItem> get recent => archive.reversed.toList();

  List<int> get years {
    final set = archive.map((p) => p.year).toSet().toList()..sort();
    return set;
  }

  List<PressItem> forYear(int year) =>
      archive.where((p) => p.year == year).toList().reversed.toList();

  int get hostileCount => archive.where((p) => p.negative).length;

  int get friendlyCount => archive.where((p) => p.positive).length;

  ScandalArc? get openArc => arc != null && !arc!.resolved ? arc : null;

  Map<String, Object?> toJson() => {
        'archive': archive.map((p) => p.toJson()).toList(),
        'arc': arc?.toJson(),
        'arcsCompleted': arcsCompleted,
        'lastHeadlineTick': lastHeadlineTick,
        'memoirTitle': memoirTitle,
        'memoirAuthor': memoirAuthor,
        'memoir': memoir,
        'obituary': obituary,
      };

  static PressState fromJson(Map<String, Object?> json) => PressState(
        archive: ((json['archive'] as List?) ?? const [])
            .map((e) => PressItem.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        arc: json['arc'] is Map
            ? ScandalArc.fromJson(Map<String, Object?>.from(json['arc'] as Map))
            : null,
        arcsCompleted: (json['arcsCompleted'] as num?)?.toInt() ?? 0,
        lastHeadlineTick: (json['lastHeadlineTick'] as num?)?.toInt() ?? 0,
        memoirTitle: json['memoirTitle'] as String?,
        memoirAuthor: json['memoirAuthor'] as String?,
        memoir: ((json['memoir'] as List?) ?? const []).map((e) => e.toString()).toList(),
        obituary: json['obituary'] as String?,
      );
}
