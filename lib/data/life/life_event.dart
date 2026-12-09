/// One authored life event. Events are pure data: the life module picks one
/// that fits the age and situation, and the shared effect language applies the
/// answer. This is what lets hundreds of events live in catalogues instead of
/// one large function.
class LifeEventDef {
  final String id;
  final String title;
  final String body;
  final int minAge;
  final int maxAge;

  /// Situation tags that must all be present, e.g. 'poor', 'married', 'rural'.
  final List<String> tags;

  /// Situation tags that must not be present.
  final List<String> excludes;
  final int weight;
  final List<LifeOption> options;

  const LifeEventDef({
    required this.id,
    required this.title,
    required this.body,
    required this.minAge,
    required this.maxAge,
    required this.options,
    this.tags = const [],
    this.excludes = const [],
    this.weight = 10,
  });
}

class LifeOption {
  final String label;
  final String hint;
  final String outcome;
  final Map<String, int> deltas;
  final List<Map<String, Object?>> emits;
  final Map<String, int> requires;

  const LifeOption({
    required this.label,
    required this.hint,
    required this.outcome,
    this.deltas = const {},
    this.emits = const [],
    this.requires = const {},
  });
}

LifeEventDef e(
  String id,
  String title,
  String body,
  int minAge,
  int maxAge,
  List<LifeOption> options, {
  List<String> tags = const [],
  List<String> excludes = const [],
  int weight = 10,
}) =>
    LifeEventDef(
      id: id,
      title: title,
      body: body,
      minAge: minAge,
      maxAge: maxAge,
      options: options,
      tags: tags,
      excludes: excludes,
      weight: weight,
    );

LifeOption o(
  String label,
  String hint,
  String outcome,
  Map<String, int> deltas, {
  List<Map<String, Object?>> emits = const [],
  Map<String, int> requires = const {},
}) =>
    LifeOption(
      label: label,
      hint: hint,
      outcome: outcome,
      deltas: deltas,
      emits: emits,
      requires: requires,
    );
