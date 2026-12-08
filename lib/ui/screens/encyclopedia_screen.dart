import 'package:material_ui/material_ui.dart';

import '../../data/encyclopedia.dart';
import '../theme.dart';
import '../widgets/common.dart';

class EncyclopediaScreen extends StatelessWidget {
  const EncyclopediaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneScaffold(
      title: 'Encyclopedia',
      child: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              'Every system is a module that publishes and listens for events. These entries '
              'describe the rules the simulation actually runs.',
              style: TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ),
          for (final entry in encyclopedia)
            Card(
              color: kPanel,
              elevation: 0,
              margin: const EdgeInsets.fromLTRB(12, 5, 12, 5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ExpansionTile(
                title: Text(entry.title, style: const TextStyle(fontSize: 13.5)),
                subtitle: Text(
                  entry.module,
                  style: const TextStyle(fontSize: 10, letterSpacing: 1, color: kGold),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                expandedAlignment: Alignment.topLeft,
                children: [
                  Text(
                    entry.body,
                    style: const TextStyle(fontSize: 12.5, height: 1.45),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
