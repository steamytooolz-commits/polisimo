import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'save_store.dart';

/// One JSON file per slot in the app's documents directory. No accounts, no
/// network: the save file is the whole game.
class FileSaveStore implements SaveStore {
  Directory? _dir;

  Future<Directory> _directory() async {
    final cached = _dir;
    if (cached != null) return cached;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/polisim_saves');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dir = dir;
    return dir;
  }

  File _fileFor(Directory dir, String slot) => File('${dir.path}/$slot.json');

  @override
  Future<Map<String, Map<String, Object?>>> readAll() async {
    final dir = await _directory();
    final out = <String, Map<String, Object?>>{};
    if (!await dir.exists()) return out;
    await for (final entity in dir.list()) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      try {
        final decoded = jsonDecode(await entity.readAsString());
        if (decoded is Map) {
          final slot = entity.uri.pathSegments.last.replaceAll('.json', '');
          out[slot] = Map<String, Object?>.from(decoded);
        }
      } catch (_) {
        // A corrupt slot should never take the whole save list down.
        continue;
      }
    }
    return out;
  }

  @override
  Future<void> write(String slot, Map<String, Object?> payload) async {
    final dir = await _directory();
    final file = _fileFor(dir, slot);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(payload), flush: true);
    if (await file.exists()) await file.delete();
    await tmp.rename(file.path);
  }

  @override
  Future<void> delete(String slot) async {
    final dir = await _directory();
    final file = _fileFor(dir, slot);
    if (await file.exists()) await file.delete();
  }
}
