import '../state/game_state.dart';
import '../../modules/persona/persona_state.dart';
import 'save_store.dart';

/// Multi-slot saves plus a single autosave slot. Ironman runs are written to
/// one fixed slot and cannot be duplicated by the UI.
class SaveService {
  final SaveStore store;
  static const String autosaveSlot = 'autosave';
  static const String ironmanSlot = 'ironman';

  SaveService(this.store);

  Future<List<SaveSlotMeta>> list() async {
    final all = await store.readAll();
    final metas = <SaveSlotMeta>[];
    all.forEach((slot, payload) {
      final meta = payload['meta'];
      if (meta is Map) {
        metas.add(SaveSlotMeta.fromJson(Map<String, Object?>.from(meta)));
      }
    });
    metas.sort((a, b) => b.savedAtMillis.compareTo(a.savedAtMillis));
    return metas;
  }

  Future<SaveSlotMeta> save(String slot, GameState state, {required String label}) async {
    final meta = SaveSlotMeta(
      slot: slot,
      label: label,
      year: state.year,
      age: state.age,
      office: state.persona.office.title,
      score: state.legacy.score,
      savedAtMillis: DateTime.now().millisecondsSinceEpoch,
      ironman: state.ironman,
      seedPhrase: state.seedPhrase,
    );
    await store.write(slot, {
      'meta': meta.toJson(),
      'state': state.toJson(),
    });
    return meta;
  }

  Future<GameState?> load(String slot) async {
    final all = await store.readAll();
    final payload = all[slot];
    if (payload == null) return null;
    final raw = payload['state'];
    if (raw is! Map) return null;
    try {
      return GameState.fromJson(Map<String, Object?>.from(raw));
    } on FormatException {
      // A save from a newer build is rejected cleanly, not half-loaded.
      return null;
    }
  }

  Future<void> delete(String slot) => store.delete(slot);

  /// Autosaves go to a dedicated slot; ironman runs overwrite their only slot.
  Future<SaveSlotMeta> autosave(GameState state) {
    final slot = state.ironman ? ironmanSlot : autosaveSlot;
    return save(slot, state, label: state.ironman ? 'Ironman run' : 'Autosave');
  }

  static String manualSlot(int index) => 'slot_$index';
}
