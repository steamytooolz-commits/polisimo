class LegacyState {
  int score;
  int billsPassed;
  int electionsWon;
  int electionsFought;
  int yearsInOffice;
  List<String> achievements;
  List<String> historyBook;
  String? epitaph;
  bool gameOver;
  String? gameOverReason;

  LegacyState({
    this.score = 0,
    this.billsPassed = 0,
    this.electionsWon = 0,
    this.electionsFought = 0,
    this.yearsInOffice = 0,
    List<String>? achievements,
    List<String>? historyBook,
    this.epitaph,
    this.gameOver = false,
    this.gameOverReason,
  })  : achievements = achievements ?? [],
        historyBook = historyBook ?? [];

  bool hasAchievement(String id) => achievements.contains(id);

  Map<String, Object?> toJson() => {
        'score': score,
        'billsPassed': billsPassed,
        'electionsWon': electionsWon,
        'electionsFought': electionsFought,
        'yearsInOffice': yearsInOffice,
        'achievements': achievements,
        'historyBook': historyBook,
        'epitaph': epitaph,
        'gameOver': gameOver,
        'gameOverReason': gameOverReason,
      };

  static LegacyState fromJson(Map<String, Object?> json) => LegacyState(
        score: (json['score'] as num?)?.toInt() ?? 0,
        billsPassed: (json['billsPassed'] as num?)?.toInt() ?? 0,
        electionsWon: (json['electionsWon'] as num?)?.toInt() ?? 0,
        electionsFought: (json['electionsFought'] as num?)?.toInt() ?? 0,
        yearsInOffice: (json['yearsInOffice'] as num?)?.toInt() ?? 0,
        achievements:
            ((json['achievements'] as List?) ?? const []).map((e) => e.toString()).toList(),
        historyBook:
            ((json['historyBook'] as List?) ?? const []).map((e) => e.toString()).toList(),
        epitaph: json['epitaph'] as String?,
        gameOver: json['gameOver'] as bool? ?? false,
        gameOverReason: json['gameOverReason'] as String?,
      );
}
