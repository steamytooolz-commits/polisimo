class Constituency {
  final String id;
  String name;
  String region;
  String incumbentPartyId;
  double margin;
  int turnout;
  int gerrymander;
  int population;
  bool hasPlayerSeat;

  Constituency({
    required this.id,
    required this.name,
    required this.region,
    required this.incumbentPartyId,
    this.margin = 6,
    this.turnout = 55,
    this.gerrymander = 0,
    this.population = 90000,
    this.hasPlayerSeat = false,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'region': region,
        'incumbentPartyId': incumbentPartyId,
        'margin': margin,
        'turnout': turnout,
        'gerrymander': gerrymander,
        'population': population,
        'hasPlayerSeat': hasPlayerSeat,
      };

  static Constituency fromJson(Map<String, Object?> json) => Constituency(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Seat',
        region: json['region'] as String? ?? 'Region',
        incumbentPartyId: json['incumbentPartyId'] as String? ?? 'unity',
        margin: (json['margin'] as num?)?.toDouble() ?? 6,
        turnout: (json['turnout'] as num?)?.toInt() ?? 55,
        gerrymander: (json['gerrymander'] as num?)?.toInt() ?? 0,
        population: (json['population'] as num?)?.toInt() ?? 90000,
        hasPlayerSeat: json['hasPlayerSeat'] as bool? ?? false,
      );
}

class ElectionOutcome {
  final int year;
  final String partyId;
  final String partyName;
  final int seatsWon;
  final double voteShare;

  const ElectionOutcome({
    required this.year,
    required this.partyId,
    required this.partyName,
    required this.seatsWon,
    required this.voteShare,
  });

  Map<String, Object?> toJson() => {
        'year': year,
        'partyId': partyId,
        'partyName': partyName,
        'seatsWon': seatsWon,
        'voteShare': voteShare,
      };

  static ElectionOutcome fromJson(Map<String, Object?> json) => ElectionOutcome(
        year: (json['year'] as num?)?.toInt() ?? 0,
        partyId: json['partyId'] as String? ?? '',
        partyName: json['partyName'] as String? ?? '',
        seatsWon: (json['seatsWon'] as num?)?.toInt() ?? 0,
        voteShare: (json['voteShare'] as num?)?.toDouble() ?? 0,
      );
}

class ElectionState {
  List<Constituency> constituencies;

  /// Which weeks of an election year contain the campaign.
  String campaignStrategy;
  int campaignSpend;
  int campaignMomentum;
  bool running;

  /// Most recent constituency level result for the player, 0-100.
  double lastVoteShare;
  double lastTurnout;

  /// Summary of the last vote, kept so the election screen can show a result
  /// without replaying the event bus.
  bool lastWon;
  int lastSeatsWon;
  String? lastLeadingPartyName;
  String? playerConstituencyId;
  List<ElectionOutcome> history;
  int lastElectionYear;
  int primariesHeld;

  ElectionState({
    List<Constituency>? constituencies,
    this.campaignStrategy = 'grassroots',
    this.campaignSpend = 0,
    this.campaignMomentum = 0,
    this.running = false,
    this.lastVoteShare = 0,
    this.lastTurnout = 0,
    this.lastWon = false,
    this.lastSeatsWon = 0,
    this.lastLeadingPartyName,
    this.playerConstituencyId,
    List<ElectionOutcome>? history,
    this.lastElectionYear = 0,
    this.primariesHeld = 0,
  })  : constituencies = constituencies ?? [],
        history = history ?? [];

  Constituency? byId(String? id) {
    if (id == null) return null;
    for (final c in constituencies) {
      if (c.id == id) return c;
    }
    return null;
  }

  Constituency? get playerSeat {
    for (final c in constituencies) {
      if (c.hasPlayerSeat) return c;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
        'constituencies': constituencies.map((c) => c.toJson()).toList(),
        'campaignStrategy': campaignStrategy,
        'campaignSpend': campaignSpend,
        'campaignMomentum': campaignMomentum,
        'running': running,
        'lastVoteShare': lastVoteShare,
        'lastTurnout': lastTurnout,
        'lastWon': lastWon,
        'lastSeatsWon': lastSeatsWon,
        'lastLeadingPartyName': lastLeadingPartyName,
        'playerConstituencyId': playerConstituencyId,
        'history': history.map((h) => h.toJson()).toList(),
        'lastElectionYear': lastElectionYear,
        'primariesHeld': primariesHeld,
      };

  static ElectionState fromJson(Map<String, Object?> json) => ElectionState(
        constituencies: ((json['constituencies'] as List?) ?? const [])
            .map((e) => Constituency.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        campaignStrategy: json['campaignStrategy'] as String? ?? 'grassroots',
        campaignSpend: (json['campaignSpend'] as num?)?.toInt() ?? 0,
        campaignMomentum: (json['campaignMomentum'] as num?)?.toInt() ?? 0,
        running: json['running'] as bool? ?? false,
        lastVoteShare: (json['lastVoteShare'] as num?)?.toDouble() ?? 0,
        lastTurnout: (json['lastTurnout'] as num?)?.toDouble() ?? 0,
        lastWon: json['lastWon'] as bool? ?? false,
        lastSeatsWon: (json['lastSeatsWon'] as num?)?.toInt() ?? 0,
        lastLeadingPartyName: json['lastLeadingPartyName'] as String?,
        playerConstituencyId: json['playerConstituencyId'] as String?,
        history: ((json['history'] as List?) ?? const [])
            .map((e) => ElectionOutcome.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastElectionYear: (json['lastElectionYear'] as num?)?.toInt() ?? 0,
        primariesHeld: (json['primariesHeld'] as num?)?.toInt() ?? 0,
      );
}
