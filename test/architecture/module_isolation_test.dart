import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The architecture rule the whole simulation rests on: modules talk through
/// the event bus and the shared state store, never by importing each other's
/// logic. This test enforces it against the real source tree.
void main() {
  final moduleDirs = Directory('lib/modules')
      .listSync()
      .whereType<Directory>()
      .toList();

  test('module logic files never import another module logic file', () {
    final offenders = <String>[];
    for (final dir in moduleDirs) {
      final name = dir.path.split(Platform.pathSeparator).last;
      for (final file in dir.listSync().whereType<File>()) {
        if (!file.path.endsWith('_module.dart')) continue;
        final source = file.readAsStringSync();
        final imports = RegExp(r"import '([^']+)';")
            .allMatches(source)
            .map((m) => m.group(1)!)
            .toList();
        for (final import in imports) {
          if (!import.endsWith('_module.dart')) continue;
          final target = import.split('/').last;
          if (target != '${name}_module.dart') {
            offenders.add('$name -> $import');
          }
        }
      }
    }
    expect(offenders, isEmpty, reason: 'Modules must use events, not imports: $offenders');
  });

  test('every module is registered exactly once in the engine', () {
    final setup = File('lib/core/game_setup.dart').readAsStringSync();
    final registered = RegExp(r'(\w+Module)\(\)')
        .allMatches(setup)
        .map((m) => m.group(1))
        .toList();
    expect(registered.length, greaterThanOrEqualTo(15));
    expect(registered.toSet().length, registered.length,
        reason: 'a module is registered twice');
    for (final name in ['CalendarModule', 'PersonaModule', 'ElectionsModule', 'LegacyModule']) {
      expect(registered, contains(name));
    }
  });

  test('the simulation core does not import module logic outside the registry', () {
    final offenders = <String>[];
    for (final file in Directory('lib/core').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      if (file.path.endsWith('game_setup.dart')) continue;
      final source = file.readAsStringSync();
      if (RegExp(r"import '[^']*_module\.dart'").hasMatch(source)) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty, reason: 'Only game_setup may wire modules: $offenders');
  });

  test('module state models are pure Dart without Flutter imports', () {
    final offenders = <String>[];
    for (final dir in moduleDirs) {
      for (final file in dir.listSync().whereType<File>()) {
        if (!file.path.endsWith('_state.dart')) continue;
        final source = file.readAsStringSync();
        if (source.contains('package:flutter') || source.contains('material_ui')) {
          offenders.add(file.path);
        }
      }
    }
    expect(offenders, isEmpty, reason: 'State models must stay Flutter free: $offenders');
  });
}
