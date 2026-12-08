class BribeRecord {
  final String id;
  String donor;
  int amount;
  int tick;
  bool exposed;
  String purpose;

  BribeRecord({
    required this.id,
    required this.donor,
    required this.amount,
    required this.tick,
    this.exposed = false,
    this.purpose = 'donation',
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'donor': donor,
        'amount': amount,
        'tick': tick,
        'exposed': exposed,
        'purpose': purpose,
      };

  static BribeRecord fromJson(Map<String, Object?> json) => BribeRecord(
        id: json['id'] as String? ?? '',
        donor: json['donor'] as String? ?? 'Unknown donor',
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        tick: (json['tick'] as num?)?.toInt() ?? 0,
        exposed: json['exposed'] as bool? ?? false,
        purpose: json['purpose'] as String? ?? 'donation',
      );
}

class CorruptionState {
  /// 0-100. How dirty the player looks to investigators.
  int suspicion;
  int slushFund;
  List<BribeRecord> ledgers;
  int prosecutorHeat;

  /// 'none', 'probe', 'charged', 'trial', 'convicted'
  String investigationStage;
  int evidence;
  bool convicted;
  int sentenceWeeks;

  CorruptionState({
    this.suspicion = 5,
    this.slushFund = 0,
    List<BribeRecord>? ledgers,
    this.prosecutorHeat = 0,
    this.investigationStage = 'none',
    this.evidence = 0,
    this.convicted = false,
    this.sentenceWeeks = 0,
  }) : ledgers = ledgers ?? [];

  int get totalBribes => ledgers.fold(0, (sum, b) => sum + b.amount);

  bool get underInvestigation => investigationStage != 'none';

  Map<String, Object?> toJson() => {
        'suspicion': suspicion,
        'slushFund': slushFund,
        'ledgers': ledgers.map((b) => b.toJson()).toList(),
        'prosecutorHeat': prosecutorHeat,
        'investigationStage': investigationStage,
        'evidence': evidence,
        'convicted': convicted,
        'sentenceWeeks': sentenceWeeks,
      };

  static CorruptionState fromJson(Map<String, Object?> json) => CorruptionState(
        suspicion: (json['suspicion'] as num?)?.toInt() ?? 5,
        slushFund: (json['slushFund'] as num?)?.toInt() ?? 0,
        ledgers: ((json['ledgers'] as List?) ?? const [])
            .map((e) => BribeRecord.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        prosecutorHeat: (json['prosecutorHeat'] as num?)?.toInt() ?? 0,
        investigationStage: json['investigationStage'] as String? ?? 'none',
        evidence: (json['evidence'] as num?)?.toInt() ?? 0,
        convicted: json['convicted'] as bool? ?? false,
        sentenceWeeks: (json['sentenceWeeks'] as num?)?.toInt() ?? 0,
      );
}
