/// One finished life in the family book.
class LifeChapter {
  final String name;
  final int born;
  final int died;
  final String rememberedFor;
  final int score;

  const LifeChapter({
    required this.name,
    required this.born,
    required this.died,
    required this.rememberedFor,
    required this.score,
  });

  Map<String, Object?> toJson() => {
        'name': name,
        'born': born,
        'died': died,
        'rememberedFor': rememberedFor,
        'score': score,
      };

  static LifeChapter fromJson(Map<String, Object?> json) => LifeChapter(
        name: json['name'] as String? ?? 'Someone',
        born: (json['born'] as num?)?.toInt() ?? 0,
        died: (json['died'] as num?)?.toInt() ?? 0,
        rememberedFor: json['rememberedFor'] as String? ?? '',
        score: (json['score'] as num?)?.toInt() ?? 0,
      );
}

/// The family across generations: reputation, grudges, inheritance and the
/// name that follows the player into every room.
class DynastyState {
  int generation;
  String familyName;
  String founderName;
  int reputation;
  String? heirName;
  int inherited;
  List<String> grudges;
  List<LifeChapter> chapters;

  DynastyState({
    this.generation = 1,
    this.familyName = '',
    this.founderName = '',
    this.reputation = 50,
    this.heirName,
    this.inherited = 0,
    List<String>? grudges,
    List<LifeChapter>? chapters,
  })  : grudges = grudges ?? [],
        chapters = chapters ?? [];

  bool get hasHeir => heirName != null;

  Map<String, Object?> toJson() => {
        'generation': generation,
        'familyName': familyName,
        'founderName': founderName,
        'reputation': reputation,
        'heirName': heirName,
        'inherited': inherited,
        'grudges': grudges,
        'chapters': chapters.map((c) => c.toJson()).toList(),
      };

  static DynastyState fromJson(Map<String, Object?> json) => DynastyState(
        generation: (json['generation'] as num?)?.toInt() ?? 1,
        familyName: json['familyName'] as String? ?? '',
        founderName: json['founderName'] as String? ?? '',
        reputation: (json['reputation'] as num?)?.toInt() ?? 50,
        heirName: json['heirName'] as String?,
        inherited: (json['inherited'] as num?)?.toInt() ?? 0,
        grudges: ((json['grudges'] as List?) ?? const []).map((e) => e.toString()).toList(),
        chapters: ((json['chapters'] as List?) ?? const [])
            .map((e) => LifeChapter.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
      );
}
