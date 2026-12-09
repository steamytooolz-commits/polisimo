import 'package:material_ui/material_ui.dart';

import '../../core/difficulty.dart';
import '../../data/character_options.dart';
import '../../data/world_factory.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';
import 'game_screen.dart';

class CreationScreen extends StatefulWidget {
  const CreationScreen({super.key});

  @override
  State<CreationScreen> createState() => _CreationScreenState();
}

class _CreationScreenState extends State<CreationScreen> {
  final _name = TextEditingController(text: 'Alex Nollen');
  late final TextEditingController _seed;
  String _backgroundId = 'activist';
  String _regionId = 'capital';
  String _partyId = 'unity';
  String _ideologyId = 'social_democrat';
  Difficulty _difficulty = Difficulty.normal;
  bool _ironman = false;
  bool _startAtBirth = true;
  bool _creating = false;

  static const _partyChoices = [
    Choice(value: 'unity', label: 'National Unity', subtitle: 'Governing centre-right'),
    Choice(value: 'labour', label: 'Labour Alliance', subtitle: 'Social democrats and unions'),
    Choice(value: 'freedom', label: 'Freedom Front', subtitle: 'Markets and liberties'),
    Choice(value: 'national', label: 'National Renewal', subtitle: 'Sovereignty and order'),
    Choice(value: 'green', label: 'Green Future', subtitle: 'Ecological politics'),
  ];

  @override
  void initState() {
    super.initState();
    _seed = TextEditingController(
      text: 'polisim-${DateTime.now().millisecondsSinceEpoch % 100000}',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _seed.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _creating = true);
    final controller = GameScope.read(context);
    final navigator = Navigator.of(context);
    try {
      await controller.newGame(NewGameConfig(
        playerName: _name.text,
        backgroundId: _backgroundId,
        regionId: _regionId,
        partyId: _partyId,
        ideologyId: _ideologyId,
        difficulty: _difficulty,
        ironman: _ironman,
        startAtBirth: _startAtBirth,
        seedPhrase: _seed.text.trim().isEmpty ? 'polisim-default' : _seed.text.trim(),
      ));
    } catch (error) {
      if (!mounted) return;
      setState(() => _creating = false);
      showToast(context, 'Could not start the career. Please try again.');
      return;
    }
    if (!mounted) return;
    navigator.pushReplacement(MaterialPageRoute(builder: (_) => const GameScreen()));
  }

  Future<void> _pickBackground() async {
    final picked = await showChoiceSheet<String>(
      context,
      title: 'Your background',
      selected: _backgroundId,
      choices: [
        for (final option in backgrounds)
          Choice(value: option.id, label: option.name, subtitle: option.blurb),
      ],
    );
    if (picked != null) setState(() => _backgroundId = picked);
  }

  Future<void> _pickRegion() async {
    final picked = await showChoiceSheet<String>(
      context,
      title: 'Where you start',
      selected: _regionId,
      choices: [
        for (final region in regions)
          Choice(value: region.id, label: region.name, subtitle: region.blurb),
      ],
    );
    if (picked != null) setState(() => _regionId = picked);
  }

  Future<void> _pickParty() async {
    final picked = await showChoiceSheet<String>(
      context,
      title: 'Your party',
      selected: _partyId,
      choices: _partyChoices,
    );
    if (picked != null) setState(() => _partyId = picked);
  }

  Future<void> _pickIdeology() async {
    final picked = await showChoiceSheet<String>(
      context,
      title: 'Your politics',
      selected: _ideologyId,
      choices: [
        for (final preset in ideologyPresets)
          Choice(value: preset.id, label: preset.name, subtitle: preset.blurb),
      ],
    );
    if (picked != null) setState(() => _ideologyId = picked);
  }

  Future<void> _pickDifficulty() async {
    final picked = await showChoiceSheet<Difficulty>(
      context,
      title: 'Difficulty',
      selected: _difficulty,
      choices: [
        for (final difficulty in Difficulty.values)
          Choice(
            value: difficulty,
            label: difficulty.label,
            subtitle: difficulty.description,
          ),
      ],
    );
    if (picked != null) setState(() => _difficulty = picked);
  }

  @override
  Widget build(BuildContext context) {
    final background =
        backgrounds.firstWhere((b) => b.id == _backgroundId, orElse: () => backgrounds.first);
    final region = regions.firstWhere((r) => r.id == _regionId, orElse: () => regions.first);
    final party = _partyChoices.firstWhere(
      (p) => p.value == _partyId,
      orElse: () => _partyChoices.first,
    );
    final ideology = ideologyPresets.firstWhere(
      (i) => i.id == _ideologyId,
      orElse: () => ideologyPresets.first,
    );

    return PhoneScaffold(
      title: 'New career',
      bottomBar: PrimaryButton(
        _creating ? 'Generating...' : (_startAtBirth ? 'Begin a life' : 'Enter politics'),
        icon: Icons.how_to_vote_outlined,
        onPressed: _creating ? null : _start,
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Where the story starts',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Start at birth', style: TextStyle(fontSize: 13)),
                      SizedBox(height: 3),
                      Text(
                        'Live from age 0: family, school, work, love, children and old age. '
                        'Politics can start later, or never. Turn this off to start at 22 '
                        'as a party worker.',
                        style: TextStyle(fontSize: 11.5, height: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: _startAtBirth,
                  onChanged: (value) => setState(() => _startAtBirth = value),
                ),
              ],
            ),
          ),
          Panel(
            title: 'Who are you',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _seed,
                  decoration: const InputDecoration(
                    labelText: 'Seed',
                    helperText: 'Same seed, same world. Share it to compare runs.',
                    helperMaxLines: 2,
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          Panel(
            title: 'Your start',
            child: CardList(
              children: [
                CardTile(
                  title: background.name,
                  subtitle: background.blurb,
                  icon: Icons.badge_outlined,
                  onTap: _pickBackground,
                ),
                CardTile(
                  title: region.name,
                  subtitle: region.blurb,
                  icon: Icons.place_outlined,
                  onTap: _pickRegion,
                ),
                CardTile(
                  title: party.label,
                  subtitle: party.subtitle,
                  icon: Icons.flag_outlined,
                  onTap: _pickParty,
                ),
                CardTile(
                  title: ideology.name,
                  subtitle: ideology.blurb,
                  icon: Icons.public,
                  onTap: _pickIdeology,
                ),
                CardTile(
                  title: _difficulty.label,
                  subtitle: _difficulty.description,
                  icon: Icons.tune,
                  onTap: _pickDifficulty,
                ),
              ],
            ),
          ),
          Panel(
            title: 'What you bring',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entry in background.stats.entries)
                      Pill(
                        text: '${entry.key} ${entry.value > 0 ? '+' : ''}${entry.value}',
                        color: entry.value >= 0 ? kMint : kCrimson,
                      ),
                    if (background.cashBonus != 0)
                      Pill(text: 'cash +${Fmt.money(background.cashBonus)}', color: kGold),
                    if (background.influenceBonus != 0)
                      Pill(
                        text: 'influence +${background.influenceBonus}',
                        color: kGold,
                      ),
                  ],
                ),
                if (background.traits.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Trait: ${background.traits.join(", ")}',
                    style: const TextStyle(fontSize: 11.5, color: Colors.white60),
                  ),
                ],
              ],
            ),
          ),
          Panel(
            title: 'Ironman',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('One life, one slot', style: TextStyle(fontSize: 13)),
                      SizedBox(height: 3),
                      Text(
                        'Autosaves every eight weeks and cannot be reloaded around. '
                        'Off by default.',
                        style: TextStyle(fontSize: 11.5, height: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: _ironman,
                  onChanged: (value) => setState(() => _ironman = value),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Simulation only. Nothing here describes a real country or a living person.',
              style: TextStyle(fontSize: 10.5, color: Colors.white38, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
