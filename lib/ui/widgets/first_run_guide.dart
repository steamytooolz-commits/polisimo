import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Four cards, shown once at the start of a new life. The guide explains the
/// one thing each new player needs before the first year passes.
class FirstRunGuide extends StatefulWidget {
  const FirstRunGuide({super.key});

  @override
  State<FirstRunGuide> createState() => _FirstRunGuideState();
}

class _FirstRunGuideState extends State<FirstRunGuide> {
  int _page = 0;

  static const _cards = [
    (
      'The year button',
      'The big button moves one year. It stops early when a decision, a letter or a case needs you. '
          'Then it changes to Next week.',
      Icons.skip_next,
      kCrimson,
    ),
    (
      'The Inbox',
      'People write when their own plans reach you. Read the letter and answer it. Their opinion of you '
          'changes with the answer.',
      Icons.mail_outline,
      kGold,
    ),
    (
      'People',
      'The People tab holds the cast. Tap a person to see their mood, their plan and what they owe. '
          'A name you remember is worth more than a number.',
      Icons.groups_outlined,
      kSteel,
    ),
    (
      'Dirt',
      'Secrets travel from person to person. Dirt shows who knows and how close the story is to print. '
          'Buy silence, confess first, or go after the source.',
      Icons.visibility_outlined,
      kMint,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final card = _cards[_page];
    return Dialog(
      backgroundColor: kPanel,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(card.$3, color: card.$4, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      card.$1,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                card.$2,
                style: const TextStyle(fontSize: 13.5, height: 1.5, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (var i = 0; i < _cards.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _page ? kCrimson : const Color(0xFF3A4052),
                        ),
                      ),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Skip'),
                  ),
                  const SizedBox(width: 4),
                  FilledButton(
                    onPressed: () {
                      if (_page == _cards.length - 1) {
                        Navigator.of(context).pop();
                      } else {
                        setState(() => _page++);
                      }
                    },
                    child: Text(_page == _cards.length - 1 ? 'Start' : 'Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
