/// One year in the life of a district, kept so the city can be read as a
/// history rather than a snapshot.
class DistrictChange {
  final int year;
  final String text;

  const DistrictChange({required this.year, required this.text});

  Map<String, Object?> toJson() => {'year': year, 'text': text};

  static DistrictChange fromJson(Map<String, Object?> json) => DistrictChange(
        year: (json['year'] as num?)?.toInt() ?? 0,
        text: json['text'] as String? ?? '',
      );
}

/// A part of the capital with its own money, mood, police and crime.
class District {
  final String id;
  String name;
  String character;
  int population;
  int wealth;
  int mood;
  int crimeRate;
  int policePresence;
  int gangStrength;
  int rentIndex;
  int unemployment;
  List<String> gangNames;
  List<DistrictChange> history;

  District({
    required this.id,
    required this.name,
    this.character = 'old town',
    this.population = 120000,
    this.wealth = 45,
    this.mood = 50,
    this.crimeRate = 30,
    this.policePresence = 40,
    this.gangStrength = 20,
    this.rentIndex = 100,
    this.unemployment = 8,
    List<String>? gangNames,
    List<DistrictChange>? history,
  })  : gangNames = gangNames ?? [],
        history = history ?? [];

  String get moodLabel {
    if (mood >= 70) return 'hopeful';
    if (mood >= 50) return 'steady';
    if (mood >= 32) return 'tired';
    return 'angry';
  }

  String get crimeLabel {
    if (crimeRate >= 70) return 'lawless';
    if (crimeRate >= 50) return 'dangerous';
    if (crimeRate >= 32) return 'uneasy';
    return 'quiet';
  }

  void addChange(int year, String text) {
    history.add(DistrictChange(year: year, text: text));
    if (history.length > 40) history.removeAt(0);
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'character': character,
        'population': population,
        'wealth': wealth,
        'mood': mood,
        'crimeRate': crimeRate,
        'policePresence': policePresence,
        'gangStrength': gangStrength,
        'rentIndex': rentIndex,
        'unemployment': unemployment,
        'gangNames': gangNames,
        'history': history.map((h) => h.toJson()).toList(),
      };

  static District fromJson(Map<String, Object?> json) => District(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'District',
        character: json['character'] as String? ?? 'old town',
        population: (json['population'] as num?)?.toInt() ?? 120000,
        wealth: (json['wealth'] as num?)?.toInt() ?? 45,
        mood: (json['mood'] as num?)?.toInt() ?? 50,
        crimeRate: (json['crimeRate'] as num?)?.toInt() ?? 30,
        policePresence: (json['policePresence'] as num?)?.toInt() ?? 40,
        gangStrength: (json['gangStrength'] as num?)?.toInt() ?? 20,
        rentIndex: (json['rentIndex'] as num?)?.toInt() ?? 100,
        unemployment: (json['unemployment'] as num?)?.toInt() ?? 8,
        gangNames: ((json['gangNames'] as List?) ?? const []).map((e) => e.toString()).toList(),
        history: ((json['history'] as List?) ?? const [])
            .map((e) => DistrictChange.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
      );
}

class CityState {
  String name;
  List<District> districts;
  int lastDriftYear;

  CityState({
    this.name = 'Varden',
    List<District>? districts,
    this.lastDriftYear = 0,
  }) : districts = districts ?? [];

  District? byId(String? id) {
    for (final district in districts) {
      if (district.id == id) return district;
    }
    return null;
  }

  District? get poorest {
    if (districts.isEmpty) return null;
    var out = districts.first;
    for (final d in districts) {
      if (d.wealth < out.wealth) out = d;
    }
    return out;
  }

  District? get mostDangerous {
    if (districts.isEmpty) return null;
    var out = districts.first;
    for (final d in districts) {
      if (d.crimeRate > out.crimeRate) out = d;
    }
    return out;
  }

  int get averageMood {
    if (districts.isEmpty) return 50;
    return (districts.map((d) => d.mood).reduce((a, b) => a + b) / districts.length).round();
  }

  /// The default five-district capital. Built once at world creation and kept
  /// stable by id through every save.
  static CityState seedDefault() => CityState(
        name: 'Varden',
        districts: [
          District(
            id: 'old_town',
            name: 'Old Town',
            character: 'The stone streets around the parliament. Money is old and so are the grudges.',
            population: 96000,
            wealth: 62,
            mood: 56,
            crimeRate: 28,
            policePresence: 58,
            gangStrength: 14,
            rentIndex: 128,
            unemployment: 5,
            gangNames: ['The Bell Alley boys'],
          ),
          District(
            id: 'docks',
            name: 'The Docks',
            character: 'Cranes, warehouses and two shifts that never quite end.',
            population: 134000,
            wealth: 34,
            mood: 43,
            crimeRate: 58,
            policePresence: 30,
            gangStrength: 55,
            rentIndex: 82,
            unemployment: 13,
            gangNames: ['Kestrel crew', 'The Longshoremen'],
          ),
          District(
            id: 'mill_quarter',
            name: 'Mill Quarter',
            character: 'Closed mills, new warehouses, and a high street with more shutters than shops.',
            population: 118000,
            wealth: 26,
            mood: 38,
            crimeRate: 62,
            policePresence: 34,
            gangStrength: 44,
            rentIndex: 71,
            unemployment: 17,
            gangNames: ['The Ash Row syndicate'],
          ),
          District(
            id: 'rich_hill',
            name: 'Rich Hill',
            character: 'Gardens, cameras and driveways long enough to hide a second car.',
            population: 61000,
            wealth: 88,
            mood: 66,
            crimeRate: 14,
            policePresence: 72,
            gangStrength: 5,
            rentIndex: 184,
            unemployment: 3,
            gangNames: [],
          ),
          District(
            id: 'outer_estates',
            name: 'Outer Estates',
            character: 'Bus stops, stairwells and a generation priced out of the centre.',
            population: 156000,
            wealth: 22,
            mood: 35,
            crimeRate: 56,
            policePresence: 26,
            gangStrength: 48,
            rentIndex: 76,
            unemployment: 15,
            gangNames: ['The North Staircase'],
          ),
        ],
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'districts': districts.map((d) => d.toJson()).toList(),
        'lastDriftYear': lastDriftYear,
      };

  static CityState fromJson(Map<String, Object?> json) => CityState(
        name: json['name'] as String? ?? 'Varden',
        districts: ((json['districts'] as List?) ?? const [])
            .map((e) => District.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastDriftYear: (json['lastDriftYear'] as num?)?.toInt() ?? 0,
      );
}
