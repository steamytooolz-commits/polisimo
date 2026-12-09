/// One time a place changed hands, with the reason it happened.
class MapFlip {
  final int year;
  final int week;
  final String fromPartyId;
  final String toPartyId;
  final String reason;

  const MapFlip({
    required this.year,
    required this.week,
    required this.fromPartyId,
    required this.toPartyId,
    required this.reason,
  });

  Map<String, Object?> toJson() => {
        'year': year,
        'week': week,
        'fromPartyId': fromPartyId,
        'toPartyId': toPartyId,
        'reason': reason,
      };

  static MapFlip fromJson(Map<String, Object?> json) => MapFlip(
        year: (json['year'] as num?)?.toInt() ?? 0,
        week: (json['week'] as num?)?.toInt() ?? 0,
        fromPartyId: json['fromPartyId'] as String? ?? '',
        toPartyId: json['toPartyId'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
      );
}

/// A ward on the living map. It keeps its holder, its margin and its history.
class MapWard {
  final String id;
  String name;
  String regionId;
  String ownerPartyId;
  int margin;
  int turnout;
  int population;
  int medianAge;
  List<MapFlip> history;

  MapWard({
    required this.id,
    required this.name,
    required this.regionId,
    this.ownerPartyId = 'unity',
    this.margin = 5,
    this.turnout = 58,
    this.population = 24000,
    this.medianAge = 38,
    List<MapFlip>? history,
  }) : history = history ?? [];

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'regionId': regionId,
        'ownerPartyId': ownerPartyId,
        'margin': margin,
        'turnout': turnout,
        'population': population,
        'medianAge': medianAge,
        'history': history.map((h) => h.toJson()).toList(),
      };

  static MapWard fromJson(Map<String, Object?> json) => MapWard(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Ward',
        regionId: json['regionId'] as String? ?? 'capital',
        ownerPartyId: json['ownerPartyId'] as String? ?? 'unity',
        margin: (json['margin'] as num?)?.toInt() ?? 5,
        turnout: (json['turnout'] as num?)?.toInt() ?? 58,
        population: (json['population'] as num?)?.toInt() ?? 24000,
        medianAge: (json['medianAge'] as num?)?.toInt() ?? 38,
        history: ((json['history'] as List?) ?? const [])
            .map((e) => MapFlip.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
      );
}

class MapRegion {
  final String id;
  String name;
  int population;
  int medianAge;
  int urbanShare;
  List<MapWard> wards;

  MapRegion({
    required this.id,
    required this.name,
    this.population = 120000,
    this.medianAge = 38,
    this.urbanShare = 60,
    List<MapWard>? wards,
  }) : wards = wards ?? [];

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'population': population,
        'medianAge': medianAge,
        'urbanShare': urbanShare,
        'wards': wards.map((w) => w.toJson()).toList(),
      };

  static MapRegion fromJson(Map<String, Object?> json) => MapRegion(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Region',
        population: (json['population'] as num?)?.toInt() ?? 120000,
        medianAge: (json['medianAge'] as num?)?.toInt() ?? 38,
        urbanShare: (json['urbanShare'] as num?)?.toInt() ?? 60,
        wards: ((json['wards'] as List?) ?? const [])
            .map((e) => MapWard.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
      );
}

class MapState {
  List<MapRegion> regions;
  int lastDriftYear;

  MapState({List<MapRegion>? regions, this.lastDriftYear = 0})
      : regions = regions ?? [];

  List<MapWard> get wards => [for (final r in regions) ...r.wards];

  MapWard? wardById(String id) {
    for (final ward in wards) {
      if (ward.id == id) return ward;
    }
    return null;
  }

  Map<String, int> get seatsByParty {
    final out = <String, int>{};
    for (final ward in wards) {
      out[ward.ownerPartyId] = (out[ward.ownerPartyId] ?? 0) + 1;
    }
    return out;
  }

  /// The most recent changes, newest first.
  List<MapFlip> get recentFlips {
    final all = <MapFlip>[];
    for (final ward in wards) {
      all.addAll(ward.history);
    }
    all.sort((a, b) {
      final byYear = b.year.compareTo(a.year);
      return byYear != 0 ? byYear : b.week.compareTo(a.week);
    });
    return all.take(12).toList();
  }

  Map<String, Object?> toJson() => {
        'regions': regions.map((r) => r.toJson()).toList(),
        'lastDriftYear': lastDriftYear,
      };

  static MapState fromJson(Map<String, Object?> json) => MapState(
        regions: ((json['regions'] as List?) ?? const [])
            .map((e) => MapRegion.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastDriftYear: (json['lastDriftYear'] as num?)?.toInt() ?? 0,
      );
}
