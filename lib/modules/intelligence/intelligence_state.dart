class IntelFile {
  final String id;
  String target;
  String subject;
  int severity;
  bool used;
  int tick;
  String leverageOn;

  IntelFile({
    required this.id,
    required this.target,
    required this.subject,
    this.severity = 30,
    this.used = false,
    this.tick = 0,
    this.leverageOn = 'party',
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'target': target,
        'subject': subject,
        'severity': severity,
        'used': used,
        'tick': tick,
        'leverageOn': leverageOn,
      };

  static IntelFile fromJson(Map<String, Object?> json) => IntelFile(
        id: json['id'] as String? ?? '',
        target: json['target'] as String? ?? 'Unknown',
        subject: json['subject'] as String? ?? 'File',
        severity: (json['severity'] as num?)?.toInt() ?? 30,
        used: json['used'] as bool? ?? false,
        tick: (json['tick'] as num?)?.toInt() ?? 0,
        leverageOn: json['leverageOn'] as String? ?? 'party',
      );
}

class IntelligenceState {
  int assets;
  int wiretaps;
  int counterIntel;
  List<IntelFile> files;
  int blackmailUsed;
  int exposure;

  IntelligenceState({
    this.assets = 1,
    this.wiretaps = 0,
    this.counterIntel = 10,
    List<IntelFile>? files,
    this.blackmailUsed = 0,
    this.exposure = 0,
  }) : files = files ?? [];

  List<IntelFile> get unused => files.where((f) => !f.used).toList();

  int get totalLeverage => unused.fold(0, (sum, f) => sum + f.severity) + assets * 5;

  Map<String, Object?> toJson() => {
        'assets': assets,
        'wiretaps': wiretaps,
        'counterIntel': counterIntel,
        'files': files.map((f) => f.toJson()).toList(),
        'blackmailUsed': blackmailUsed,
        'exposure': exposure,
      };

  static IntelligenceState fromJson(Map<String, Object?> json) => IntelligenceState(
        assets: (json['assets'] as num?)?.toInt() ?? 1,
        wiretaps: (json['wiretaps'] as num?)?.toInt() ?? 0,
        counterIntel: (json['counterIntel'] as num?)?.toInt() ?? 10,
        files: ((json['files'] as List?) ?? const [])
            .map((e) => IntelFile.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        blackmailUsed: (json['blackmailUsed'] as num?)?.toInt() ?? 0,
        exposure: (json['exposure'] as num?)?.toInt() ?? 0,
      );
}
