/// A weekly decision the player is offered. Cards are produced by modules but
/// are pure data so they serialise cleanly, can be authored in the balance
/// layer, and can be resolved by one generic effect applier.
class DecisionCard {
  final String id;
  final String module;

  /// 'life', 'politics' or 'world' - drives the colour coded chip in the UI.
  final String category;
  final String title;
  final String body;
  final int expiresTick;
  final List<CardOption> options;

  const DecisionCard({
    required this.id,
    required this.module,
    required this.category,
    required this.title,
    required this.body,
    required this.expiresTick,
    required this.options,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'module': module,
        'category': category,
        'title': title,
        'body': body,
        'expiresTick': expiresTick,
        'options': options.map((o) => o.toJson()).toList(),
      };

  static DecisionCard fromJson(Map<String, Object?> json) => DecisionCard(
        id: json['id'] as String? ?? '',
        module: json['module'] as String? ?? 'unknown',
        category: json['category'] as String? ?? 'life',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        expiresTick: (json['expiresTick'] as num?)?.toInt() ?? 0,
        options: ((json['options'] as List?) ?? const [])
            .map((o) => CardOption.fromJson(Map<String, Object?>.from(o as Map)))
            .toList(),
      );
}

class CardOption {
  final String id;
  final String label;

  /// Short trade-off summary shown under the button before committing.
  final String hint;

  /// What the player is told afterwards, in the voice of the world.
  final String outcome;
  final Map<String, int> deltas;

  /// Events published when this option resolves, e.g. {'type': 'BribeAccepted'}.
  final List<Map<String, Object?>> emits;

  /// Requirements, key -> minimum value. 'cash', 'stat:ruthlessness', ...
  final Map<String, int> requires;

  const CardOption({
    required this.id,
    required this.label,
    required this.hint,
    required this.outcome,
    this.deltas = const {},
    this.emits = const [],
    this.requires = const {},
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'label': label,
        'hint': hint,
        'outcome': outcome,
        'deltas': deltas,
        'emits': emits,
        'requires': requires,
      };

  static CardOption fromJson(Map<String, Object?> json) => CardOption(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        hint: json['hint'] as String? ?? '',
        outcome: json['outcome'] as String? ?? '',
        deltas: _intMap(json['deltas']),
        emits: ((json['emits'] as List?) ?? const [])
            .map((e) => Map<String, Object?>.from(e as Map))
            .toList(),
        requires: _intMap(json['requires']),
      );

  static Map<String, int> _intMap(Object? value) {
    if (value is! Map) return const {};
    return value.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
  }
}
