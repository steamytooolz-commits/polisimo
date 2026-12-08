import 'package:material_ui/material_ui.dart';

import '../../core/save/save_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';
import 'achievements_screen.dart';
import 'creation_screen.dart';
import 'debug_bus_screen.dart';
import 'encyclopedia_screen.dart';
import 'game_screen.dart';
import 'saves_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<SaveSlotMeta> _saves = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSaves();
  }

  Future<void> _loadSaves() async {
    final saves = await GameScope.read(context).listSaves();
    if (!mounted) return;
    setState(() {
      _saves = saves;
      _loading = false;
    });
  }

  Future<void> _continue(SaveSlotMeta save) async {
    final controller = GameScope.read(context);
    final loaded = await controller.load(save.slot);
    if (!mounted) return;
    if (!loaded) {
      showToast(context, 'That save could not be read.');
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
    _loadSaves();
  }

  @override
  Widget build(BuildContext context) {
    final latest = _saves.isEmpty ? null : _saves.first;
    return PhoneScaffold(
      title: 'Polisim',
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            latest == null ? 'Start a new career' : 'Continue - ${latest.label}',
            icon: latest == null ? Icons.person_add_alt_1 : Icons.play_arrow,
            onPressed: _loading
                ? null
                : () {
                    if (latest == null) {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CreationScreen()),
                      );
                    } else {
                      _continue(latest);
                    }
                  },
          ),
          if (latest != null) ...[
            const SizedBox(height: 8),
            PrimaryButton(
              'Start a new career',
              filled: false,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreationScreen()),
              ),
            ),
          ],
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          const Text(
            'POLISIM',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: kGold,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'A political life, from the ward to the palace, and back down again.',
            style: TextStyle(fontSize: 13.5, color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 18),
          if (latest != null)
            CardList(
              children: [
                CardTile(
                  title: '${latest.label} - ${latest.office}',
                  subtitle: 'Year ${latest.year}, age ${latest.age} - score ${latest.score}'
                      '${latest.ironman ? " - ironman" : ""}',
                  icon: Icons.history,
                  trailing: const Icon(Icons.play_arrow, size: 20, color: kGold),
                  onTap: () => _continue(latest),
                ),
              ],
            ),
          const SizedBox(height: 10),
          CardList(
            children: [
              CardTile(
                title: 'Load / save',
                subtitle: 'Three manual slots and the autosave',
                icon: Icons.save_outlined,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SavesScreen()),
                  );
                  _loadSaves();
                },
              ),
              CardTile(
                title: 'Encyclopedia',
                subtitle: 'How every system works',
                icon: Icons.menu_book_outlined,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EncyclopediaScreen()),
                ),
              ),
              CardTile(
                title: 'Achievements',
                subtitle: 'What you have managed so far',
                icon: Icons.military_tech_outlined,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                ),
              ),
              CardTile(
                title: 'Event bus debug panel',
                subtitle: 'Watch the simulation talk to itself',
                icon: Icons.sensors,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DebugBusScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Panel(
            title: 'The simulator',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fifteen systems, one event bus. Elections move the media, the media moves '
                  'your party, your party moves the legislature, the legislature moves the '
                  'economy, and the economy decides whether you keep your job.',
                  style: TextStyle(fontSize: 12.5, height: 1.45, color: Colors.white70),
                ),
                SizedBox(height: 8),
                Text(
                  'One week per turn. Ages, terms, factions, prosecutors and neighbours all keep '
                  'their own clocks. Same seed and same choices, same history.',
                  style: TextStyle(fontSize: 12.5, height: 1.45, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Offline. No account. Everything is saved on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, color: Colors.white38),
            ),
          ),
        ],
      ),
    );
  }
}
