class Country {
  final String id;
  String name;
  String posture;
  int relation;
  bool ally;
  bool sanctioned;
  bool atWar;
  int trade;
  int military;

  Country({
    required this.id,
    required this.name,
    this.posture = 'neutral',
    this.relation = 0,
    this.ally = false,
    this.sanctioned = false,
    this.atWar = false,
    this.trade = 30,
    this.military = 40,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'posture': posture,
        'relation': relation,
        'ally': ally,
        'sanctioned': sanctioned,
        'atWar': atWar,
        'trade': trade,
        'military': military,
      };

  static Country fromJson(Map<String, Object?> json) => Country(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Country',
        posture: json['posture'] as String? ?? 'neutral',
        relation: (json['relation'] as num?)?.toInt() ?? 0,
        ally: json['ally'] as bool? ?? false,
        sanctioned: json['sanctioned'] as bool? ?? false,
        atWar: json['atWar'] as bool? ?? false,
        trade: (json['trade'] as num?)?.toInt() ?? 30,
        military: (json['military'] as num?)?.toInt() ?? 40,
      );
}

class DiplomacyState {
  List<Country> countries;
  int reputation;
  int summitCount;

  DiplomacyState({
    List<Country>? countries,
    this.reputation = 50,
    this.summitCount = 0,
  }) : countries = countries ?? [];

  Country? byId(String id) {
    for (final c in countries) {
      if (c.id == id) return c;
    }
    return null;
  }

  bool get atWar => countries.any((c) => c.atWar);

  Map<String, Object?> toJson() => {
        'countries': countries.map((c) => c.toJson()).toList(),
        'reputation': reputation,
        'summitCount': summitCount,
      };

  static DiplomacyState fromJson(Map<String, Object?> json) => DiplomacyState(
        countries: ((json['countries'] as List?) ?? const [])
            .map((e) => Country.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        reputation: (json['reputation'] as num?)?.toInt() ?? 50,
        summitCount: (json['summitCount'] as num?)?.toInt() ?? 0,
      );
}
