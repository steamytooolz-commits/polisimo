import 'dart:math' as math;

/// A policy position in five dimensions. Parties, factions and the player all
/// carry one; distance between two vectors drives faction loyalty, coalition
/// maths and whether a bill feels "on brand".
class Ideology {
  /// -100 (state socialism) .. +100 (free market).
  final int economy;

  /// -100 (progressive) .. +100 (traditional).
  final int social;

  /// -100 (libertarian) .. +100 (authoritarian).
  final int authority;

  /// 0 .. 100 green priorities.
  final int environment;

  /// 0 .. 100 national sovereignty / nativism.
  final int nationalism;

  const Ideology({
    this.economy = 0,
    this.social = 0,
    this.authority = 0,
    this.environment = 30,
    this.nationalism = 30,
  });

  double distanceTo(Ideology other) {
    final de = (economy - other.economy) / 2.0;
    final ds = (social - other.social) / 2.0;
    final da = (authority - other.authority) / 1.6;
    final dv = (environment - other.environment) / 1.2;
    final dn = (nationalism - other.nationalism) / 1.8;
    return math.sqrt(de * de + ds * ds + da * da + dv * dv + dn * dn);
  }

  String get label {
    if (economy < -35 && social < -25) return 'Democratic socialist';
    if (economy < -20) return 'Social democrat';
    if (economy > 45 && social > 30) return 'National conservative';
    if (economy > 45) return 'Market liberal';
    if (authority > 45) return 'Strong-state centrist';
    if (environment > 60) return 'Green';
    return 'Centrist';
  }

  Map<String, Object?> toJson() => {
        'economy': economy,
        'social': social,
        'authority': authority,
        'environment': environment,
        'nationalism': nationalism,
      };

  static Ideology fromJson(Map<String, Object?> json) => Ideology(
        economy: (json['economy'] as num?)?.toInt() ?? 0,
        social: (json['social'] as num?)?.toInt() ?? 0,
        authority: (json['authority'] as num?)?.toInt() ?? 0,
        environment: (json['environment'] as num?)?.toInt() ?? 30,
        nationalism: (json['nationalism'] as num?)?.toInt() ?? 30,
      );
}

class Faction {
  final String id;
  String name;
  Ideology ideology;

  /// 0-100. Below 30 the faction starts looking for a new party.
  int loyalty;

  /// Share of the party, 0-100.
  int size;
  String? leaderNpcId;

  Faction({
    required this.id,
    required this.name,
    required this.ideology,
    this.loyalty = 60,
    this.size = 20,
    this.leaderNpcId,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'ideology': ideology.toJson(),
        'loyalty': loyalty,
        'size': size,
        'leaderNpcId': leaderNpcId,
      };

  static Faction fromJson(Map<String, Object?> json) => Faction(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Faction',
        ideology: Ideology.fromJson(Map<String, Object?>.from(
            (json['ideology'] as Map?) ?? const {'economy': 0, 'social': 0, 'authority': 0})),
        loyalty: (json['loyalty'] as num?)?.toInt() ?? 60,
        size: (json['size'] as num?)?.toInt() ?? 20,
        leaderNpcId: json['leaderNpcId'] as String?,
      );
}

class Party {
  final String id;
  String name;
  String abbrev;
  Ideology ideology;
  List<Faction> factions;
  int seats;
  int support;
  String? leaderNpcId;
  String? leaderName;

  Party({
    required this.id,
    required this.name,
    required this.abbrev,
    required this.ideology,
    List<Faction>? factions,
    this.seats = 0,
    this.support = 20,
    this.leaderNpcId,
    this.leaderName,
  }) : factions = factions ?? [];

  Faction? factionById(String id) {
    for (final f in factions) {
      if (f.id == id) return f;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'abbrev': abbrev,
        'ideology': ideology.toJson(),
        'factions': factions.map((f) => f.toJson()).toList(),
        'seats': seats,
        'support': support,
        'leaderNpcId': leaderNpcId,
        'leaderName': leaderName,
      };

  static Party fromJson(Map<String, Object?> json) => Party(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Party',
        abbrev: json['abbrev'] as String? ?? '?',
        ideology: Ideology.fromJson(Map<String, Object?>.from(
            (json['ideology'] as Map?) ?? const {'economy': 0, 'social': 0, 'authority': 0})),
        factions: ((json['factions'] as List?) ?? const [])
            .map((e) => Faction.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        seats: (json['seats'] as num?)?.toInt() ?? 0,
        support: (json['support'] as num?)?.toInt() ?? 20,
        leaderNpcId: json['leaderNpcId'] as String?,
        leaderName: json['leaderName'] as String?,
      );
}

class PartyState {
  List<Party> parties;
  String playerPartyId;
  Ideology playerIdeology;

  /// Standing inside the player's own party, 0-100.
  int standing;

  /// Support in a leadership primary, 0-100.
  int primarySupport;
  bool isLeader;
  int discipline;
  List<String> promises;

  PartyState({
    List<Party>? parties,
    this.playerPartyId = 'unity',
    this.playerIdeology = const Ideology(),
    this.standing = 35,
    this.primarySupport = 0,
    this.isLeader = false,
    this.discipline = 60,
    List<String>? promises,
  })  : parties = parties ?? [],
        promises = promises ?? [];

  Party? get playerParty {
    for (final p in parties) {
      if (p.id == playerPartyId) return p;
    }
    return null;
  }

  Party? byId(String id) {
    for (final p in parties) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// How well the player's own views fit their party. Below 40 the whips start
  /// noticing.
  int get ideologicalFit {
    final party = playerParty;
    if (party == null) return 50;
    return (100 - party.ideology.distanceTo(playerIdeology) * 1.6).clamp(0, 100).round();
  }

  Map<String, Object?> toJson() => {
        'parties': parties.map((p) => p.toJson()).toList(),
        'playerPartyId': playerPartyId,
        'playerIdeology': playerIdeology.toJson(),
        'standing': standing,
        'primarySupport': primarySupport,
        'isLeader': isLeader,
        'discipline': discipline,
        'promises': promises,
      };

  static PartyState fromJson(Map<String, Object?> json) => PartyState(
        parties: ((json['parties'] as List?) ?? const [])
            .map((e) => Party.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        playerPartyId: json['playerPartyId'] as String? ?? 'unity',
        playerIdeology: Ideology.fromJson(Map<String, Object?>.from(
            (json['playerIdeology'] as Map?) ?? const {'economy': 0, 'social': 0, 'authority': 0})),
        standing: (json['standing'] as num?)?.toInt() ?? 35,
        primarySupport: (json['primarySupport'] as num?)?.toInt() ?? 0,
        isLeader: json['isLeader'] as bool? ?? false,
        discipline: (json['discipline'] as num?)?.toInt() ?? 60,
        promises: ((json['promises'] as List?) ?? const []).map((e) => e.toString()).toList(),
      );
}
