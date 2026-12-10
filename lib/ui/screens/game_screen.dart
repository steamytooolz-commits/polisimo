import 'package:material_ui/material_ui.dart';

import '../../core/state/game_state.dart';
import '../../modules/persona/persona_state.dart';
import '../tabs/life_tab.dart';
import '../tabs/log_tab.dart';
import '../tabs/politics_tab.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/decision_sheet.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/game_scope.dart';
import 'achievements_screen.dart';
import 'campaign_screen.dart';
import 'debug_bus_screen.dart';
import 'election_screen.dart';
import 'encyclopedia_screen.dart';
import 'end_screen.dart';
import 'inbox_screen.dart';
import 'dirt_screen.dart';
import 'city_screen.dart';
import 'activities_screen.dart';
import 'crime_screen.dart';
import 'syndicate_screen.dart';
import 'plots_screen.dart';
import 'family_screen.dart';
import 'life_timeline_screen.dart';
import 'map_screen.dart';
import 'money_screen.dart';
import 'office_screen.dart';
import 'people_screen.dart';
import 'perks_screen.dart';
import 'press_screen.dart';
import 'saves_screen.dart';
import 'school_screen.dart';
import 'work_screen.dart';
import '../tabs/world_tab.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showGuideOnce());
  }

  void _showGuideOnce() {
    if (!mounted) return;
    final state = GameScope.read(context).state;
    if (state == null || state.guideSeen) return;
    state.guideSeen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const FirstRunGuide(),
    );
  }

  void _advanceWeek() {
    final controller = GameScope.read(context);
    final ended = controller.advanceWeek();
    if (!mounted) return;
    if (ended) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EndScreen()));
      return;
    }
    if (controller.cards.isNotEmpty) {
      showDecisionSheet(context);
    }
  }

  void _advanceYear() {
    final controller = GameScope.read(context);
    final ended = controller.advanceYear();
    if (!mounted) return;
    if (ended) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EndScreen()));
      return;
    }
    if (controller.cards.isNotEmpty) {
      showDecisionSheet(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Polisim',
        child: Center(child: Text('No career loaded.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.persona.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InboxScreen()),
            ),
            icon: Badge(
              isLabelVisible: state.cast.unreadCount > 0,
              label: Text('${state.cast.unreadCount}'),
              child: const Icon(Icons.mail_outline),
            ),
          ),
          IconButton(
            tooltip: 'Decisions',
            onPressed: () => showDecisionSheet(context),
            icon: Badge(
              isLabelVisible: controller.cards.isNotEmpty,
              label: Text('${controller.cards.length}'),
              child: const Icon(Icons.inbox_outlined),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Menu',
            onSelected: (value) async {
              switch (value) {
                case 'inbox':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const InboxScreen()),
                  );
                case 'dirt':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DirtScreen()),
                  );
                case 'city':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CityScreen()),
                  );
                case 'crime':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CrimeScreen()),
                  );
                case 'syndicate':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SyndicateScreen()),
                  );
                case 'activities':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ActivitiesScreen()),
                  );
                case 'plots':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PlotsScreen()),
                  );
                case 'saves':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SavesScreen()),
                  );
                case 'election':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ElectionScreen()),
                  );
                case 'campaign':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CampaignScreen()),
                  );
                case 'office':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OfficeScreen()),
                  );
                case 'press':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PressScreen()),
                  );
                case 'perks':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PerksScreen()),
                  );
                case 'encyclopedia':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EncyclopediaScreen()),
                  );
                case 'achievements':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                  );
                case 'bus':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DebugBusScreen()),
                  );
                case 'family':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FamilyScreen()),
                  );
                case 'school':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SchoolScreen()),
                  );
                case 'work':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WorkScreen()),
                  );
                case 'money':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MoneyScreen()),
                  );
                case 'timeline':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LifeTimelineScreen()),
                  );
                case 'map':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MapScreen()),
                  );
                case 'end':
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EndScreen()),
                  );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'end', child: Text('Career summary')),
              PopupMenuItem(value: 'inbox', child: Text('Inbox')),
              PopupMenuItem(value: 'dirt', child: Text('Dirt')),
              PopupMenuItem(value: 'city', child: Text('City')),
              PopupMenuItem(value: 'crime', child: Text('Crime')),
              PopupMenuItem(value: 'syndicate', child: Text('Syndicate')),
              PopupMenuItem(value: 'plots', child: Text('Plots')),
              PopupMenuItem(value: 'activities', child: Text('Skills and activities')),
              PopupMenuItem(value: 'family', child: Text('Family')),
              PopupMenuItem(value: 'school', child: Text('School')),
              PopupMenuItem(value: 'work', child: Text('Work')),
              PopupMenuItem(value: 'money', child: Text('Money and home')),
              PopupMenuItem(value: 'timeline', child: Text('Life story')),
              PopupMenuItem(value: 'map', child: Text('Country map')),
              PopupMenuItem(value: 'campaign', child: Text('Campaign room')),
              PopupMenuItem(value: 'office', child: Text('Your office')),
              PopupMenuItem(value: 'election', child: Text('Election centre')),
              PopupMenuItem(value: 'press', child: Text('Press archive')),
              PopupMenuItem(value: 'perks', child: Text('Perks')),
              PopupMenuItem(value: 'saves', child: Text('Saves')),
              PopupMenuItem(value: 'encyclopedia', child: Text('Encyclopedia')),
              PopupMenuItem(value: 'achievements', child: Text('Achievements')),
              PopupMenuItem(value: 'bus', child: Text('Event bus')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            _Hud(state: state, onOpenDecisions: () => showDecisionSheet(context)),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  LifeTab(),
                  PoliticsTab(),
                  PeopleScreen(),
                  WorldTab(),
                  LogTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: PrimaryButton(
                state.isOver
                    ? 'Read the history'
                    : (controller.needsWeeklyAttention ? 'Next week' : 'Next year'),
                icon: state.isOver
                    ? Icons.menu_book
                    : (controller.needsWeeklyAttention
                        ? Icons.fast_forward
                        : Icons.skip_next),
                onPressed: state.isOver
                    ? () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const EndScreen()),
                        )
                    : (controller.needsWeeklyAttention ? _advanceWeek : _advanceYear),
              ),
            ),
            NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (index) => setState(() => _tab = index),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'Life'),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_outlined),
                  label: 'Politics',
                ),
                NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'People'),
                NavigationDestination(icon: Icon(Icons.public_outlined), label: 'World'),
                NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Log'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  final GameState state;
  final VoidCallback onOpenDecisions;

  const _Hud({required this.state, required this.onOpenDecisions});

  @override
  Widget build(BuildContext context) {
    final p = state.persona;
    final cards = state.pendingCards.length;
    return Container(
      width: double.infinity,
      color: kPanel,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'W${state.week} - ${state.year} - age ${state.age}',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                ),
              ),
              const SizedBox(width: 8),
              Pill(
                text: state.clock.seasonName(state.age),
                color: state.clock.isCampaignSeason ? kCrimson : kSteel,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${p.office.title} - ${state.parties.playerParty?.abbrev ?? "--"}',
            style: const TextStyle(fontSize: 10.5, color: kGold, letterSpacing: 0.6),
          ),
          const SizedBox(height: 7),
          StatsGrid(
            minCellWidth: 82,
            children: [
              StatCell(
                label: 'Cash',
                value: Fmt.money(p.cash),
                color: p.cash < 0 ? kCrimson : kMint,
              ),
              StatCell(
                label: 'Approval',
                value: '${p.approval}',
                color: Fmt.moodColor(p.approval),
              ),
              StatCell(
                label: 'Health',
                value: '${p.health}',
                color: Fmt.moodColor(p.health),
              ),
              StatCell(
                label: 'Standing',
                value: '${state.parties.standing}',
                color: Fmt.moodColor(state.parties.standing),
              ),
              StatCell(
                label: 'Influence',
                value: '${p.influence}',
                color: kGold,
              ),
            ],
          ),
          if (cards > 0) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: onOpenDecisions,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: kCrimson.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kCrimson.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inbox_outlined, size: 18, color: kCrimson),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cards == 1
                            ? 'One decision is waiting on your desk'
                            : '$cards decisions are waiting on your desk',
                        style: const TextStyle(fontSize: 12, color: Colors.white, height: 1.3),
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18, color: Colors.white38),
                  ],
                ),
              ),
            ),
          ],
          if (state.media.lastHeadline != null) ...[
            const SizedBox(height: 7),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: kPanelHigh,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                state.media.lastHeadline!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10.5, letterSpacing: 0.4, color: kGold),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
