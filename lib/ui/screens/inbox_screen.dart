import 'package:material_ui/material_ui.dart';

import '../../modules/cast/cast_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The inbox. Three people usually have something to say: a request, a warning,
/// an invitation or a threat. Every message comes from a real person in the run.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Inbox',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final messages = state.cast.inbox;
    final unread = state.cast.unreadCount;

    return PhoneScaffold(
      title: 'Inbox',
      child: ListView(
        key: const Key('inbox-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'Waiting for you',
            trailing: unread == 0 ? 'all read' : '$unread unread',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unread >= 3
                      ? 'Three people want an answer. They wrote because of something '
                          'that happened in ${state.year}, not because the calendar told them to.'
                      : 'People write when their own plans reach you. Read one, answer one. '
                          'The world moves either way.',
                  style: const TextStyle(fontSize: 12.5, height: 1.45, color: Colors.white70),
                ),
              ],
            ),
          ),
          if (messages.isEmpty)
            const Panel(
              title: 'No letters yet',
              child: EmptyNote('Give the cast a little time. They are busy with their own lives.'),
            ),
          for (final message in messages)
            _MessageTile(
              message: message,
              fromName: state.people.byId(message.fromId)?.name ?? 'a sender who did not sign',
              onRead: () {
                controller.act('messageRead', {'messageId': message.id});
                showToast(context, 'Marked as read.');
              },
              onReply: (reply) {
                controller.act('messageReply', {
                  'messageId': message.id,
                  'reply': reply,
                });
                showToast(context, 'Your answer is on its way.');
              },
            ),
        ],
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  final CastMessage message;
  final String fromName;
  final VoidCallback onRead;
  final void Function(String reply) onReply;

  const _MessageTile({
    required this.message,
    required this.fromName,
    required this.onRead,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final colour = switch (message.kind) {
      'threat' => kCrimson,
      'warning' => kGold,
      'request' => kSteel,
      'invite' => kMint,
      _ => Colors.white60,
    };
    return Panel(
      title: message.subject,
      trailing: '${message.kindLabel} · W${message.week}, ${message.year}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fromName,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colour),
          ),
          const SizedBox(height: 5),
          Text(
            message.body,
            style: const TextStyle(fontSize: 13, height: 1.48),
          ),
          const SizedBox(height: 8),
          if (message.replied)
            const Text(
              'You answered this one.',
              style: TextStyle(fontSize: 11.5, color: kMint),
            )
          else
            ActionWrap([
              if (!message.read) SmallAction('Mark read', onPressed: onRead),
              SmallAction('Help', onPressed: () => onReply('help')),
              SmallAction('Meet', onPressed: () => onReply('meet')),
              SmallAction('Warn', onPressed: () => onReply('warn')),
              SmallAction('Refuse', onPressed: () => onReply('refuse')),
            ]),
        ],
      ),
    );
  }
}
