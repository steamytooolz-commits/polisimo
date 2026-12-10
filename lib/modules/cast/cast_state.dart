/// A letter, text, call or note from one person to another.
///
/// Messages are the part of the world the player reads. They are written from
/// real state: a person's mood, their plan, what they remember and what they
/// owe. A message can wait for an answer without stopping the calendar.
class CastMessage {
  final String id;
  final String fromId;
  final String toId;
  final int year;
  final int week;
  final String kind;
  final String subject;
  final String body;
  bool read;
  bool replied;

  CastMessage({
    required this.id,
    required this.fromId,
    this.toId = 'player',
    required this.year,
    required this.week,
    this.kind = 'text',
    required this.subject,
    required this.body,
    this.read = false,
    this.replied = false,
  });

  String get kindLabel => switch (kind) {
        'text' => 'Text message',
        'letter' => 'Letter',
        'call' => 'Phone call',
        'note' => 'Note',
        'threat' => 'Threat',
        'invite' => 'Invitation',
        'warning' => 'Warning',
        'request' => 'Request',
        _ => 'Message',
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'fromId': fromId,
        'toId': toId,
        'year': year,
        'week': week,
        'kind': kind,
        'subject': subject,
        'body': body,
        'read': read,
        'replied': replied,
      };

  static CastMessage fromJson(Map<String, Object?> json) => CastMessage(
        id: json['id'] as String? ?? '',
        fromId: json['fromId'] as String? ?? '',
        toId: json['toId'] as String? ?? 'player',
        year: (json['year'] as num?)?.toInt() ?? 0,
        week: (json['week'] as num?)?.toInt() ?? 0,
        kind: json['kind'] as String? ?? 'text',
        subject: json['subject'] as String? ?? 'A message',
        body: json['body'] as String? ?? '',
        read: json['read'] as bool? ?? false,
        replied: json['replied'] as bool? ?? false,
      );
}

/// One stop in a secret's journey. The week is 0 for older saves that only
/// recorded the year.
class SecretCarrier {
  final String personId;
  final int year;
  final int week;

  const SecretCarrier({required this.personId, required this.year, this.week = 0});

  Map<String, Object?> toJson() => {
        'personId': personId,
        'year': year,
        'week': week,
      };

  static SecretCarrier fromJson(Map<String, Object?> json) => SecretCarrier(
        personId: json['personId'] as String? ?? '',
        year: (json['year'] as num?)?.toInt() ?? 0,
        week: (json['week'] as num?)?.toInt() ?? 0,
      );
}

/// A fact somebody would rather keep quiet.
class Secret {
  final String id;

  /// The person the secret is about, or 'player'.
  final String subjectId;
  final String kind;
  final String text;
  final int year;
  final int severity;
  final String holderId;
  final List<String> knownBy;
  bool exposed;

  /// How far the story has travelled and how close it is to print.
  int pressure;
  int weeksAlive;

  /// Who learned it, and in which week. The first stop is the original holder.
  final List<SecretCarrier> carrierTrail;

  Secret({
    required this.id,
    required this.subjectId,
    required this.kind,
    required this.text,
    required this.year,
    this.severity = 2,
    required this.holderId,
    List<String>? knownBy,
    this.exposed = false,
    this.pressure = 0,
    this.weeksAlive = 0,
    List<SecretCarrier>? carrierTrail,
  })  : knownBy = knownBy ?? [],
        carrierTrail = carrierTrail ??
            [SecretCarrier(personId: holderId, year: year)];

  int get worth => severity * 900;

  String get subjectLabel => subjectId == 'player' ? 'You' : subjectId;

  Map<String, Object?> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'kind': kind,
        'text': text,
        'year': year,
        'severity': severity,
        'holderId': holderId,
        'knownBy': knownBy,
        'exposed': exposed,
        'pressure': pressure,
        'weeksAlive': weeksAlive,
        'carrierTrail': carrierTrail.map((c) => c.toJson()).toList(),
      };

  static Secret fromJson(Map<String, Object?> json) => Secret(
        id: json['id'] as String? ?? '',
        subjectId: json['subjectId'] as String? ?? 'player',
        kind: json['kind'] as String? ?? 'rumour',
        text: json['text'] as String? ?? '',
        year: (json['year'] as num?)?.toInt() ?? 0,
        severity: (json['severity'] as num?)?.toInt() ?? 2,
        holderId: json['holderId'] as String? ?? '',
        knownBy: ((json['knownBy'] as List?) ?? const []).map((e) => e.toString()).toList(),
        exposed: json['exposed'] as bool? ?? false,
        pressure: (json['pressure'] as num?)?.toInt() ?? 0,
        weeksAlive: (json['weeksAlive'] as num?)?.toInt() ?? 0,
        carrierTrail: json['carrierTrail'] is List
            ? ((json['carrierTrail'] as List)
                .map((e) => SecretCarrier.fromJson(Map<String, Object?>.from(e as Map)))
                .toList())
            : null,
      );
}

/// A secret turned into leverage. A holder can call it in once.
class Leverage {
  final String id;
  final String holderId;
  final String targetId;
  final String secretId;
  final int power;
  final int year;
  bool used;

  Leverage({
    required this.id,
    required this.holderId,
    required this.targetId,
    required this.secretId,
    required this.power,
    required this.year,
    this.used = false,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'holderId': holderId,
        'targetId': targetId,
        'secretId': secretId,
        'power': power,
        'year': year,
        'used': used,
      };

  static Leverage fromJson(Map<String, Object?> json) => Leverage(
        id: json['id'] as String? ?? '',
        holderId: json['holderId'] as String? ?? '',
        targetId: json['targetId'] as String? ?? '',
        secretId: json['secretId'] as String? ?? '',
        power: (json['power'] as num?)?.toInt() ?? 20,
        year: (json['year'] as num?)?.toInt() ?? 0,
        used: json['used'] as bool? ?? false,
      );
}

/// Everything the cast remembers outside its own heads: the inbox, the dirt
/// and the favours that can be called in.
class CastState {
  List<CastMessage> messages;
  List<Secret> secrets;
  List<Leverage> leverage;
  int lettersWritten;
  int secretsFound;
  int fallingsOut;

  CastState({
    List<CastMessage>? messages,
    List<Secret>? secrets,
    List<Leverage>? leverage,
    this.lettersWritten = 0,
    this.secretsFound = 0,
    this.fallingsOut = 0,
  })  : messages = messages ?? [],
        secrets = secrets ?? [],
        leverage = leverage ?? [];

  List<CastMessage> get inbox =>
      messages.where((m) => m.toId == 'player').toList().reversed.toList();

  List<CastMessage> get unread => inbox.where((m) => !m.read).toList();

  int get unreadCount => unread.length;

  List<Secret> get playerSecrets =>
      secrets.where((s) => s.subjectId == 'player' && !s.exposed).toList();

  List<Secret> get knownSecrets =>
      secrets.where((s) => s.knownBy.contains('player') && !s.exposed).toList();

  Secret? secretById(String id) {
    for (final secret in secrets) {
      if (secret.id == id) return secret;
    }
    return null;
  }

  List<Leverage> get liveLeverage => leverage.where((l) => !l.used).toList();

  void addMessage(CastMessage message) {
    messages.add(message);
    lettersWritten += 1;
    if (messages.length > 80) messages.removeRange(0, messages.length - 80);
  }

  void addSecret(Secret secret) {
    secrets.add(secret);
    secretsFound += 1;
    if (secrets.length > 80) secrets.removeRange(0, secrets.length - 80);
  }

  Map<String, Object?> toJson() => {
        'messages': messages.map((m) => m.toJson()).toList(),
        'secrets': secrets.map((s) => s.toJson()).toList(),
        'leverage': leverage.map((l) => l.toJson()).toList(),
        'lettersWritten': lettersWritten,
        'secretsFound': secretsFound,
        'fallingsOut': fallingsOut,
      };

  static CastState fromJson(Map<String, Object?> json) => CastState(
        messages: ((json['messages'] as List?) ?? const [])
            .map((e) => CastMessage.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        secrets: ((json['secrets'] as List?) ?? const [])
            .map((e) => Secret.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        leverage: ((json['leverage'] as List?) ?? const [])
            .map((e) => Leverage.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        lettersWritten: (json['lettersWritten'] as num?)?.toInt() ?? 0,
        secretsFound: (json['secretsFound'] as num?)?.toInt() ?? 0,
        fallingsOut: (json['fallingsOut'] as num?)?.toInt() ?? 0,
      );
}
