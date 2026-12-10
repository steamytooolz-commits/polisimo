import 'package:material_ui/material_ui.dart';

import '../../modules/cast/cast_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_scope.dart';

/// The little black book: who knows what, what it is worth, and what can still
/// be called in. Exposure and blackmail both start here.
class DirtScreen extends StatelessWidget {
  const DirtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final state = controller.state;
    if (state == null) {
      return const PhoneScaffold(
        title: 'Dirt',
        child: Center(child: Text('No life loaded.')),
      );
    }
    final known = state.cast.knownSecrets;
    final leverage = state.cast.leverage.where((l) => !l.used).toList();

    return PhoneScaffold(
      title: 'Dirt',
      child: ListView(
        key: const Key('dirt-list'),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Panel(
            title: 'What you know',
            trailing: '${known.length} files',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A secret is only worth what the right person will pay for it. '
                  'Blackmail keeps it quiet and costs a friendship. Exposure ends '
                  'the argument and starts a scandal.',
                  style: const TextStyle(fontSize: 12, height: 1.45, color: Colors.white60),
                ),
              ],
            ),
          ),
          if (known.isEmpty)
            const Panel(
              title: 'Nothing yet',
              child: EmptyNote(
                'You have heard rumours. Nothing you could put on paper. Talk to people, '
                'or let them talk to you.',
              ),
            ),
          for (final secret in known)
            _SecretTile(
              secret: secret,
              subject: state.people.byId(secret.subjectId)?.name ?? 'a name the file lost',
              knownBy: _peopleWhoKnow(state, secret),
              trail: _trail(state, secret),
              onBlackmail: () {
                controller.act('blackmailSecret', {'secretId': secret.id});
                showToast(context, 'You made the call.');
              },
              onExpose: () {
                controller.act('exposeSecret', {'secretId': secret.id});
                showToast(context, 'You put it in the open.');
              },
            ),
          Panel(
            title: 'What they have on you',
            trailing: '${state.cast.playerSecrets.length} live',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.cast.playerSecrets.isEmpty)
                  const EmptyNote('Nothing that would end a career. Yet.')
                else
                  for (final secret in state.cast.playerSecrets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            secret.text,
                            style: const TextStyle(fontSize: 12.5, height: 1.4),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${secret.year} · severity ${secret.severity}/5 · '
                            'pressure ${secret.pressure}/100 · known by ${_peopleWhoKnow(state, secret)}',
                            style: const TextStyle(fontSize: 11, color: kCrimson),
                          ),
                          if (_trail(state, secret).isNotEmpty) ...[
                            const SizedBox(height: 5),
                            for (final stop in _trail(state, secret).take(6))
                              Text(
                                stop,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.white54,
                                  height: 1.35,
                                ),
                              ),
                          ],
                          const SizedBox(height: 6),
                          ActionWrap([
                            SmallAction('Buy silence', onPressed: () {
                              controller.act('buySilence', {'secretId': secret.id});
                              showToast(context, 'You paid for quiet.');
                            }),
                            SmallAction('Confess first', filled: true, onPressed: () {
                              controller.act('confessSecret', {'secretId': secret.id});
                              showToast(context, 'You told it first.');
                            }),
                            SmallAction('Attack the source', onPressed: () {
                              controller.act('attackSource', {'secretId': secret.id});
                              showToast(context, 'You went after the source.');
                            }),
                          ]),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          Panel(
            title: 'Favours that can be called in',
            trailing: '${leverage.length} live',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (leverage.isEmpty)
                  const EmptyNote('Nobody owes you enough to act on it.')
                else
                  for (final lever in leverage)
                    KeyValueRow(
                      state.people.byId(lever.holderId)?.name ?? 'a name the file lost',
                      '${lever.power} power · from ${lever.year}',
                      valueColor: kGold,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _peopleWhoKnow(dynamic state, Secret secret) {
    final names = <String>[];
    for (final id in secret.knownBy) {
      if (id == 'player') continue;
      if (id == 'press') {
        names.add('the press');
        continue;
      }
      final person = state.people.byId(id);
      if (person != null) names.add(person.name);
    }
    if (names.isEmpty) return 'nobody';
    if (names.length <= 3) return names.join(', ');
    return '${names.take(3).join(', ')} and ${names.length - 3} more';
  }

  List<String> _trail(dynamic state, Secret secret) {
    final out = <String>[];
    for (final stop in secret.carrierTrail) {
      final name = stop.personId == 'press'
          ? 'the press'
          : (state.people.byId(stop.personId)?.name ?? 'a person now gone');
      final when = stop.week > 0 ? '${stop.year} W${stop.week}' : '${stop.year}';
      out.add('$when · $name');
    }
    return out;
  }
}

class _SecretTile extends StatelessWidget {
  final Secret secret;
  final String subject;
  final String knownBy;
  final List<String> trail;
  final VoidCallback onBlackmail;
  final VoidCallback onExpose;

  const _SecretTile({
    required this.secret,
    required this.subject,
    required this.knownBy,
    required this.trail,
    required this.onBlackmail,
    required this.onExpose,
  });

  @override
  Widget build(BuildContext context) {
    return Panel(
      title: subject,
      trailing: '${secret.year} · severity ${secret.severity}/5',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(secret.text, style: const TextStyle(fontSize: 13, height: 1.45)),
          const SizedBox(height: 4),
          Text(
            'Known by: $knownBy. Pressure: ${secret.pressure}/100.',
            style: const TextStyle(fontSize: 11, color: Colors.white54, height: 1.4),
          ),
          if (trail.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              'How it travelled',
              style: TextStyle(fontSize: 10, color: kGold.withValues(alpha: 0.8)),
            ),
            for (final stop in trail.take(8))
              Text(
                stop,
                style: const TextStyle(fontSize: 10.5, color: Colors.white54, height: 1.35),
              ),
          ],
          const SizedBox(height: 6),
          Text(
            'Worth about \$${secret.worth}. A blackmail costs their goodwill. '
            'Exposure costs you their goodwill and gives the press a story.',
            style: const TextStyle(fontSize: 11, height: 1.4, color: Colors.white54),
          ),
          const SizedBox(height: 6),
          ActionWrap([
            SmallAction('Blackmail', filled: true, onPressed: onBlackmail),
            SmallAction('Expose', onPressed: onExpose),
          ]),
        ],
      ),
    );
  }
}
