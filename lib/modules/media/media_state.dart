class MediaOutlet {
  final String id;
  String name;
  String kind;

  /// -100 hostile 0 neutral +100 friendly.
  int bias;
  int reach;
  int relationship;

  MediaOutlet({
    required this.id,
    required this.name,
    required this.kind,
    this.bias = 0,
    this.reach = 50,
    this.relationship = 40,
  });

  bool get friendly => relationship >= 60;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'kind': kind,
        'bias': bias,
        'reach': reach,
        'relationship': relationship,
      };

  static MediaOutlet fromJson(Map<String, Object?> json) => MediaOutlet(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Outlet',
        kind: json['kind'] as String? ?? 'print',
        bias: (json['bias'] as num?)?.toInt() ?? 0,
        reach: (json['reach'] as num?)?.toInt() ?? 50,
        relationship: (json['relationship'] as num?)?.toInt() ?? 40,
      );
}

class Scandal {
  final String id;
  String title;
  int severity;
  int tick;
  bool resolved;
  String? source;
  String? consequence;

  Scandal({
    required this.id,
    required this.title,
    required this.severity,
    required this.tick,
    this.resolved = false,
    this.source,
    this.consequence,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'severity': severity,
        'tick': tick,
        'resolved': resolved,
        'source': source,
        'consequence': consequence,
      };

  static Scandal fromJson(Map<String, Object?> json) => Scandal(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Scandal',
        severity: (json['severity'] as num?)?.toInt() ?? 10,
        tick: (json['tick'] as num?)?.toInt() ?? 0,
        resolved: json['resolved'] as bool? ?? false,
        source: json['source'] as String?,
        consequence: json['consequence'] as String?,
      );
}

class MediaState {
  List<MediaOutlet> outlets;
  List<Scandal> scandals;
  int pressRelations;
  int socialFollowing;
  int scandalHeat;
  String? lastHeadline;
  int headlineTick;

  MediaState({
    List<MediaOutlet>? outlets,
    List<Scandal>? scandals,
    this.pressRelations = 45,
    this.socialFollowing = 500,
    this.scandalHeat = 0,
    this.lastHeadline,
    this.headlineTick = 0,
  })  : outlets = outlets ?? [],
        scandals = scandals ?? [];

  List<Scandal> get openScandals => scandals.where((s) => !s.resolved).toList();

  /// Combined damage of unresolved scandals.
  int get scandalPressure => openScandals.fold(0, (sum, s) => sum + s.severity);

  Map<String, Object?> toJson() => {
        'outlets': outlets.map((o) => o.toJson()).toList(),
        'scandals': scandals.map((s) => s.toJson()).toList(),
        'pressRelations': pressRelations,
        'socialFollowing': socialFollowing,
        'scandalHeat': scandalHeat,
        'lastHeadline': lastHeadline,
        'headlineTick': headlineTick,
      };

  static MediaState fromJson(Map<String, Object?> json) => MediaState(
        outlets: ((json['outlets'] as List?) ?? const [])
            .map((e) => MediaOutlet.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        scandals: ((json['scandals'] as List?) ?? const [])
            .map((e) => Scandal.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        pressRelations: (json['pressRelations'] as num?)?.toInt() ?? 45,
        socialFollowing: (json['socialFollowing'] as num?)?.toInt() ?? 500,
        scandalHeat: (json['scandalHeat'] as num?)?.toInt() ?? 0,
        lastHeadline: json['lastHeadline'] as String?,
        headlineTick: (json['headlineTick'] as num?)?.toInt() ?? 0,
      );
}
