import 'package:material_ui/material_ui.dart';

import '../../core/save/save_service.dart';
import '../../core/save/save_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';
import 'game_screen.dart';

class SavesScreen extends StatefulWidget {
  const SavesScreen({super.key});

  @override
  State<SavesScreen> createState() => _SavesScreenState();
}

class _SavesScreenState extends State<SavesScreen> {
  late Future<List<SaveSlotMeta>> _future;

  @override
  void initState() {
    super.initState();
    _future = GameScope.read(context).listSaves();
  }

  void _refresh() {
    setState(() => _future = GameScope.read(context).listSaves());
  }

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final canSave = controller.hasGame && !(controller.state?.ironman ?? false);
    return PhoneScaffold(
      title: 'Saves',
      child: FutureBuilder<List<SaveSlotMeta>>(
        future: _future,
        builder: (context, snapshot) {
          final saves = snapshot.data ?? const <SaveSlotMeta>[];
          return ListView(
            padding: const EdgeInsets.only(bottom: 20),
            children: [
              if (controller.hasGame)
                Panel(
                  title: 'Save this run',
                  trailing: canSave ? null : 'Ironman - autosave only',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 1; i <= 3; i++)
                        SmallAction(
                          'Slot $i',
                          filled: true,
                          onPressed: canSave
                              ? () async {
                                  await controller.saveTo(SaveService.manualSlot(i));
                                  _refresh();
                                  if (!context.mounted) return;
                                  showToast(context, 'Saved to slot $i.');
                                }
                              : null,
                        ),
                    ],
                  ),
                ),
              if (saves.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: EmptyNote('No saves yet. Start a career first.'),
                ),
              for (final save in saves)
                Card(
                  color: kPanel,
                  elevation: 0,
                  margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      '${save.label} - ${save.office}',
                      style: const TextStyle(fontSize: 13.5),
                    ),
                    subtitle: Text(
                      'Year ${save.year}, age ${save.age} - score ${save.score}'
                      '${save.ironman ? " - ironman" : ""}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.play_arrow, size: 20),
                          onPressed: () async {
                            final ok = await controller.load(save.slot);
                            if (!context.mounted) return;
                            if (!ok) {
                              showToast(context, 'Could not read that save.');
                              return;
                            }
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const GameScreen()),
                              (route) => route.isFirst,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () async {
                            await controller.deleteSave(save.slot);
                            _refresh();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
