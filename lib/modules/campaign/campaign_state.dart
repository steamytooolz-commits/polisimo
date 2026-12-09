/// One ward (or constituency) inside a campaign. Results are decided ward by
/// ward so the player can read why an area went the way it did.
class Ward {
  final String id;
  String name;
  String region;

  /// Baseline support for the player's party, 0-100.
  int lean;
  int turnout;
  int size;

  /// 0-100. Local incumbency advantage held by [incumbentPartyId].
  int incumbency;
  String incumbentPartyId;

  double lastShare;
  String? lastWinner;

  /// 0-100. Pressure the rival machines put on this ward this campaign.
  int opponentPressure;

  /// Cash the rivals spent here, for the breakdown screen.
  int opponentSpend;

  Ward({
    required this.id,
    required this.name,
    required this.region,
    this.lean = 40,
    this.turnout = 58,
    this.size = 10000,
    this.incumbency = 4,
    this.incumbentPartyId = 'unity',
    this.lastShare = 0,
    this.lastWinner,
    this.opponentPressure = 0,
    this.opponentSpend = 0,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'region': region,
        'lean': lean,
        'turnout': turnout,
        'size': size,
        'incumbency': incumbency,
        'incumbentPartyId': incumbentPartyId,
        'lastShare': lastShare,
        'lastWinner': lastWinner,
        'opponentPressure': opponentPressure,
        'opponentSpend': opponentSpend,
      };

  static Ward fromJson(Map<String, Object?> json) => Ward(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Ward',
        region: json['region'] as String? ?? 'Region',
        lean: (json['lean'] as num?)?.toInt() ?? 40,
        turnout: (json['turnout'] as num?)?.toInt() ?? 58,
        size: (json['size'] as num?)?.toInt() ?? 10000,
        incumbency: (json['incumbency'] as num?)?.toInt() ?? 4,
        incumbentPartyId: json['incumbentPartyId'] as String? ?? 'unity',
        lastShare: (json['lastShare'] as num?)?.toDouble() ?? 0,
        lastWinner: json['lastWinner'] as String?,
        opponentPressure: (json['opponentPressure'] as num?)?.toInt() ?? 0,
        opponentSpend: (json['opponentSpend'] as num?)?.toInt() ?? 0,
      );
}

/// One thing that happened on the trail, in order.
class CampaignEvent {
  final int week;
  final int year;
  final String kind;
  final String headline;
  final int impact;

  const CampaignEvent({
    required this.week,
    required this.year,
    required this.kind,
    required this.headline,
    required this.impact,
  });

  Map<String, Object?> toJson() => {
        'week': week,
        'year': year,
        'kind': kind,
        'headline': headline,
        'impact': impact,
      };

  static CampaignEvent fromJson(Map<String, Object?> json) => CampaignEvent(
        week: (json['week'] as num?)?.toInt() ?? 0,
        year: (json['year'] as num?)?.toInt() ?? 0,
        kind: json['kind'] as String? ?? 'event',
        headline: json['headline'] as String? ?? '',
        impact: (json['impact'] as num?)?.toInt() ?? 0,
      );
}

/// A ward result with the reason it happened, shown in the breakdown screen.
class WardResult {
  final String wardId;
  final String name;
  final double share;
  final double turnout;
  final String winnerPartyId;
  final String winnerName;
  final String reason;

  const WardResult({
    required this.wardId,
    required this.name,
    required this.share,
    required this.turnout,
    required this.winnerPartyId,
    required this.winnerName,
    required this.reason,
  });

  Map<String, Object?> toJson() => {
        'wardId': wardId,
        'name': name,
        'share': share,
        'turnout': turnout,
        'winnerPartyId': winnerPartyId,
        'winnerName': winnerName,
        'reason': reason,
      };

  static WardResult fromJson(Map<String, Object?> json) => WardResult(
        wardId: json['wardId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        share: (json['share'] as num?)?.toDouble() ?? 0,
        turnout: (json['turnout'] as num?)?.toDouble() ?? 0,
        winnerPartyId: json['winnerPartyId'] as String? ?? '',
        winnerName: json['winnerName'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
      );
}

/// A rival party's campaign machine. It has money, targets and a temper.
class OpponentCampaign {
  final String partyId;
  String name;
  int funds;
  int spend;
  List<String> targetWardIds;
  bool negative;
  int endorsements;
  String lastMove;

  OpponentCampaign({
    required this.partyId,
    required this.name,
    this.funds = 0,
    this.spend = 0,
    List<String>? targetWardIds,
    this.negative = false,
    this.endorsements = 0,
    this.lastMove = 'Still setting up the office.',
  }) : targetWardIds = targetWardIds ?? [];

  Map<String, Object?> toJson() => {
        'partyId': partyId,
        'name': name,
        'funds': funds,
        'spend': spend,
        'targetWardIds': targetWardIds,
        'negative': negative,
        'endorsements': endorsements,
        'lastMove': lastMove,
      };

  static OpponentCampaign fromJson(Map<String, Object?> json) => OpponentCampaign(
        partyId: json['partyId'] as String? ?? '',
        name: json['name'] as String? ?? 'Rival',
        funds: (json['funds'] as num?)?.toInt() ?? 0,
        spend: (json['spend'] as num?)?.toInt() ?? 0,
        targetWardIds: ((json['targetWardIds'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        negative: json['negative'] as bool? ?? false,
        endorsements: (json['endorsements'] as num?)?.toInt() ?? 0,
        lastMove: json['lastMove'] as String? ?? '',
      );
}

class CampaignState {
  bool active;
  String office;
  int weeksLeft;
  int week;
  double polling;
  double marginOfError;
  int momentum;
  int funds;
  int groundSpend;
  int airSpend;
  bool negative;
  List<String> endorsements;
  List<CampaignEvent> events;
  List<Ward> wards;
  List<WardResult> lastWards;
  Map<String, int> lastSeatsByParty;
  bool lastWon;
  double lastShare;
  String? lastOffice;
  int campaignsFought;
  int campaignsWon;
  bool leadershipChallenge;
  int primariesWon;
  int coalitionTalks;
  String? coalitionPartnerId;
  bool coalitionFormed;
  bool hungParliament;
  List<OpponentCampaign> opponents;

  /// Tick of the last resolved campaign, so other systems can avoid
  /// double-counting the same result.
  int lastResolvedTick;

  CampaignState({
    this.active = false,
    this.office = 'councillor',
    this.weeksLeft = 0,
    this.week = 0,
    this.polling = 30,
    this.marginOfError = 3.5,
    this.momentum = 0,
    this.funds = 0,
    this.groundSpend = 0,
    this.airSpend = 0,
    this.negative = false,
    List<String>? endorsements,
    List<CampaignEvent>? events,
    List<Ward>? wards,
    List<WardResult>? lastWards,
    Map<String, int>? lastSeatsByParty,
    this.lastWon = false,
    this.lastShare = 0,
    this.lastOffice,
    this.campaignsFought = 0,
    this.campaignsWon = 0,
    this.leadershipChallenge = false,
    this.primariesWon = 0,
    this.coalitionTalks = 0,
    this.coalitionPartnerId,
    this.coalitionFormed = false,
    this.hungParliament = false,
    List<OpponentCampaign>? opponents,
    this.lastResolvedTick = -999,
    this.playerPartyId = 'unity',
  })  : endorsements = endorsements ?? [],
        events = events ?? [],
        wards = wards ?? [],
        lastWards = lastWards ?? [],
        lastSeatsByParty = lastSeatsByParty ?? {},
        opponents = opponents ?? [];

  bool get isLocal => office == 'councillor' || office == 'mayor';

  bool get inCampaign => active && weeksLeft > 0;

  /// Party the player fought for in the last campaign.
  String playerPartyId;

  int get wardsWon => lastWards.where((w) => w.winnerPartyId == playerPartyId).length;

  void setPlayerParty(String id) => playerPartyId = id;

  int get wardsTarget => (lastWards.length / 2).floor() + 1;

  Map<String, Object?> toJson() => {
        'active': active,
        'office': office,
        'weeksLeft': weeksLeft,
        'week': week,
        'polling': polling,
        'marginOfError': marginOfError,
        'momentum': momentum,
        'funds': funds,
        'groundSpend': groundSpend,
        'airSpend': airSpend,
        'negative': negative,
        'endorsements': endorsements,
        'events': events.map((e) => e.toJson()).toList(),
        'wards': wards.map((w) => w.toJson()).toList(),
        'lastWards': lastWards.map((w) => w.toJson()).toList(),
        'lastSeatsByParty': lastSeatsByParty,
        'lastWon': lastWon,
        'lastShare': lastShare,
        'lastOffice': lastOffice,
        'campaignsFought': campaignsFought,
        'campaignsWon': campaignsWon,
        'leadershipChallenge': leadershipChallenge,
        'primariesWon': primariesWon,
        'coalitionTalks': coalitionTalks,
        'coalitionPartnerId': coalitionPartnerId,
        'coalitionFormed': coalitionFormed,
        'hungParliament': hungParliament,
        'opponents': opponents.map((o) => o.toJson()).toList(),
        'lastResolvedTick': lastResolvedTick,
        'playerPartyId': playerPartyId,
      };

  static CampaignState fromJson(Map<String, Object?> json) => CampaignState(
        active: json['active'] as bool? ?? false,
        office: json['office'] as String? ?? 'councillor',
        weeksLeft: (json['weeksLeft'] as num?)?.toInt() ?? 0,
        week: (json['week'] as num?)?.toInt() ?? 0,
        polling: (json['polling'] as num?)?.toDouble() ?? 30,
        marginOfError: (json['marginOfError'] as num?)?.toDouble() ?? 3.5,
        momentum: (json['momentum'] as num?)?.toInt() ?? 0,
        funds: (json['funds'] as num?)?.toInt() ?? 0,
        groundSpend: (json['groundSpend'] as num?)?.toInt() ?? 0,
        airSpend: (json['airSpend'] as num?)?.toInt() ?? 0,
        negative: json['negative'] as bool? ?? false,
        endorsements: ((json['endorsements'] as List?) ?? const []).map((e) => e.toString()).toList(),
        events: ((json['events'] as List?) ?? const [])
            .map((e) => CampaignEvent.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        wards: ((json['wards'] as List?) ?? const [])
            .map((e) => Ward.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastWards: ((json['lastWards'] as List?) ?? const [])
            .map((e) => WardResult.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastSeatsByParty: ((json['lastSeatsByParty'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        lastWon: json['lastWon'] as bool? ?? false,
        lastShare: (json['lastShare'] as num?)?.toDouble() ?? 0,
        lastOffice: json['lastOffice'] as String?,
        campaignsFought: (json['campaignsFought'] as num?)?.toInt() ?? 0,
        campaignsWon: (json['campaignsWon'] as num?)?.toInt() ?? 0,
        leadershipChallenge: json['leadershipChallenge'] as bool? ?? false,
        primariesWon: (json['primariesWon'] as num?)?.toInt() ?? 0,
        coalitionTalks: (json['coalitionTalks'] as num?)?.toInt() ?? 0,
        coalitionPartnerId: json['coalitionPartnerId'] as String?,
        coalitionFormed: json['coalitionFormed'] as bool? ?? false,
        hungParliament: json['hungParliament'] as bool? ?? false,
        opponents: ((json['opponents'] as List?) ?? const [])
            .map((e) => OpponentCampaign.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lastResolvedTick: (json['lastResolvedTick'] as num?)?.toInt() ?? -999,
        playerPartyId: json['playerPartyId'] as String? ?? 'unity',
      );

  /// Human readable state for the campaign header.
  String get stageLabel {
    if (!active) return lastOffice == null ? 'No campaign running' : 'Between campaigns';
    if (weeksLeft > 4) return 'Ground campaign';
    if (weeksLeft > 1) return 'Final stretch';
    return 'Polling day week';
  }
}
