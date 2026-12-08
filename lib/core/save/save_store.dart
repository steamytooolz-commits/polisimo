/// Storage abstraction so saves can be swapped for an in-memory store in tests.
abstract class SaveStore {
  Future<Map<String, Map<String, Object?>>> readAll();
  Future<void> write(String slot, Map<String, Object?> payload);
  Future<void> delete(String slot);
}

/// Test double and fallback.
class MemorySaveStore implements SaveStore {
  final Map<String, Map<String, Object?>> slots = {};

  @override
  Future<Map<String, Map<String, Object?>>> readAll() async =>
      Map<String, Map<String, Object?>>.from(slots);

  @override
  Future<void> write(String slot, Map<String, Object?> payload) async {
    slots[slot] = payload;
  }

  @override
  Future<void> delete(String slot) async {
    slots.remove(slot);
  }
}

class SaveSlotMeta {
  final String slot;
  final String label;
  final int year;
  final int age;
  final String office;
  final int score;
  final int savedAtMillis;
  final bool ironman;
  final String seedPhrase;

  const SaveSlotMeta({
    required this.slot,
    required this.label,
    required this.year,
    required this.age,
    required this.office,
    required this.score,
    required this.savedAtMillis,
    required this.ironman,
    required this.seedPhrase,
  });

  Map<String, Object?> toJson() => {
        'slot': slot,
        'label': label,
        'year': year,
        'age': age,
        'office': office,
        'score': score,
        'savedAtMillis': savedAtMillis,
        'ironman': ironman,
        'seedPhrase': seedPhrase,
      };

  static SaveSlotMeta fromJson(Map<String, Object?> json) => SaveSlotMeta(
        slot: json['slot'] as String? ?? '',
        label: json['label'] as String? ?? '',
        year: (json['year'] as num?)?.toInt() ?? 0,
        age: (json['age'] as num?)?.toInt() ?? 0,
        office: json['office'] as String? ?? '',
        score: (json['score'] as num?)?.toInt() ?? 0,
        savedAtMillis: (json['savedAtMillis'] as num?)?.toInt() ?? 0,
        ironman: json['ironman'] as bool? ?? false,
        seedPhrase: json['seedPhrase'] as String? ?? '',
      );
}
