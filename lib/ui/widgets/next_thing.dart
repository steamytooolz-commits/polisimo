import 'package:material_ui/material_ui.dart';

import '../../core/state/game_state.dart';
import '../screens/campaign_screen.dart';
import '../screens/crime_screen.dart';
import '../screens/inbox_screen.dart';
import '../screens/plots_screen.dart';
import '../screens/syndicate_screen.dart';
import '../theme.dart';

/// The first thing on the home tab: what is waiting, and one tap to it.
class NextThing extends StatelessWidget {
  final GameState state;
  final VoidCallback onOpenDecisions;

  const NextThing({
    super.key,
    required this.state,
    required this.onOpenDecisions,
  });

  @override
  Widget build(BuildContext context) {
    final item = _item(context);
    if (item == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: item.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: item.color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 17, color: item.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, height: 1.3, color: Colors.white70),
                ),
              ),
              const Icon(Icons.chevron_right, size: 17, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }

  ({String text, IconData icon, Color color, VoidCallback onTap})? _item(BuildContext context) {
    if (state.pendingCards.isNotEmpty) {
      return (
        text: state.pendingCards.length == 1
            ? 'A decision is waiting. Tap to answer it.'
            : '${state.pendingCards.length} decisions are waiting. Tap to answer them.',
        icon: Icons.inbox_outlined,
        color: kCrimson,
        onTap: onOpenDecisions,
      );
    }
    if (state.cast.unreadCount > 0) {
      return (
        text: state.cast.unreadCount == 1
            ? 'One person wrote to you. Open the Inbox.'
            : '${state.cast.unreadCount} people wrote to you. Open the Inbox.',
        icon: Icons.mail_outline,
        color: kGold,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const InboxScreen()),
        ),
      );
    }
    if (state.crime.caseFile != null && !state.crime.caseFile!.resolved) {
      return (
        text: 'A case file is open. Read the evidence against you.',
        icon: Icons.gavel_outlined,
        color: kCrimson,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CrimeScreen()),
        ),
      );
    }
    if (state.plots.known.isNotEmpty) {
      return (
        text: 'A plot has a name on it. Read the quiet room.',
        icon: Icons.account_tree_outlined,
        color: kGold,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PlotsScreen()),
        ),
      );
    }
    if (state.campaign.active) {
      return (
        text: 'The campaign is live. This week matters.',
        icon: Icons.campaign_outlined,
        color: kSteel,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CampaignScreen()),
        ),
      );
    }
    if (state.syndicate.atWar) {
      return (
        text: 'The syndicate is at war. Someone is not coming back.',
        icon: Icons.local_fire_department_outlined,
        color: kCrimson,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SyndicateScreen()),
        ),
      );
    }
    return null;
  }
}
