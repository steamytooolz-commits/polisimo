import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'intelligence_state.dart';

/// Spies, informants, wiretaps and blackmail files. Leverage is the quiet
/// currency that makes votes and appointments cheaper.
class IntelligenceModule extends SimModule {
  @override
  String get id => 'intelligence';

  @override
  int get order => 65;

  @override
  Set<String> get interests => {
        EventTypes.electionHeld,
        EventTypes.investigationOpened,
        EventTypes.coupAttempted,
        EventTypes.billPassed,
        EventTypes.scandalExposed,
        EventTypes.appointed,
      };

  @override
  void onTick(SimContext ctx) {
    final intel = ctx.intelligence;
    final p = ctx.persona;

    if (intel.assets > 0 && ctx.week % 8 == 0 && ctx.rng.chance(0.55)) {
      final file = IntelFile(
        id: ctx.newId('file'),
        target: ctx.rng.pick(const [
          'Party treasurer',
          'Junior minister',
          'Newspaper proprietor',
          'Union president',
          'Opposition whip',
        ]),
        subject: ctx.rng.pick(const [
          'undisclosed property',
          'a private clinic bill',
          'an offshore account',
          'a hotel room receipt',
          'a second family',
        ]),
        severity: ctx.rng.range(15, 55),
        tick: ctx.tick,
        leverageOn: ctx.rng.pick(const ['party', 'media', 'opposition', 'union']),
      );
      intel.files.add(file);
      ctx.note('An informant handed over a file on the ${file.target.toLowerCase()}.');
    }

    if (intel.files.length > 8) intel.files.removeAt(0);

    intel.exposure = SimContext.clamp(
      intel.exposure + (intel.wiretaps > 2 ? 2 : 0) - (intel.counterIntel > 30 ? 1 : 0),
      0,
      100,
    );
    intel.counterIntel = SimContext.clamp(intel.counterIntel - 1, 0, 100);

    if (intel.exposure > 65 && ctx.rng.chance(0.03)) {
      ctx.emit(EventTypes.infoLeaked, data: {'severity': 25});
      ctx.note('Your own operation was leaked. Embarrassing.', cause: 'intel exposure');
      intel.exposure = SimContext.clamp(intel.exposure - 30, 0, 100);
    }

    if (p.office.rank >= 4 && ctx.week % 15 == 0) _blackmailCard(ctx);
  }

  void _blackmailCard(SimContext ctx) {
    final file = ctx.intelligence.unused.isEmpty ? null : ctx.intelligence.unused.first;
    if (file == null) return;
    final id = 'intel_${ctx.tick}';
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: 'A file on the ${file.target.toLowerCase()}',
      body: 'Your source photographed the ${file.subject}. It could swing a vote, '
          'or it could sit in a drawer and keep quiet.',
      expiresTick: ctx.tick + 3,
      options: [
        CardOption(
          id: 'use',
          label: 'Use it',
          hint: 'Leverage up, exposure up.',
          outcome: 'The vote moved. Nobody asked why.',
          deltas: {'p.influence': 5, 'intel.exposure': 12, 'p.integrity': -4},
          emits: [
            {'type': EventTypes.blackmailUsed, 'target': file.target, 'severity': file.severity},
          ],
        ),
        const CardOption(
          id: 'hold',
          label: 'Keep it in the drawer',
          hint: 'No risk. No benefit.',
          outcome: 'The file stayed in the safe. Options are valuable on their own.',
          deltas: {'p.influence': 1},
        ),
        CardOption(
          id: 'leak',
          label: 'Leak it to the press',
          hint: 'Hurts the target, hurts your reputation.',
          outcome: 'The story ran. So did the questions about your sources.',
          deltas: {'p.notoriety': 5, 'media.press': 2, 'p.approval': -2},
          emits: [
            {'type': EventTypes.infoLeaked, 'severity': 20, 'target': file.target},
          ],
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final intel = ctx.intelligence;
    switch (event.type) {
      case EventTypes.electionHeld:
        intel.exposure = SimContext.clamp(intel.exposure - 5, 0, 100);
      case EventTypes.investigationOpened:
        if (event.str('target').isNotEmpty && event.str('target') != 'player') {
          intel.assets = (intel.assets + 1).clamp(0, 20);
        }
      case EventTypes.scandalExposed:
        intel.exposure = SimContext.clamp(intel.exposure + 3, 0, 100);
      case EventTypes.appointed:
        if (event.n('crony') == 1) {
          intel.exposure = SimContext.clamp(intel.exposure + 2, 0, 100);
        }
      default:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'recruitSpy':
        if (ctx.persona.cash < 6000) return true;
        ctx.persona.cash -= 6000;
        ctx.intelligence.assets = (ctx.intelligence.assets + 1).clamp(0, 20);
        ctx.intelligence.exposure = SimContext.clamp(ctx.intelligence.exposure + 3, 0, 100);
        ctx.emit(EventTypes.spyRecruited, data: {'assets': ctx.intelligence.assets});
        ctx.note('A new asset signed on for \$6,000 a year.');
        return true;
      case 'useIntelFile':
        final id = args['fileId'] as String?;
        for (final file in ctx.intelligence.files) {
          if (file.id != id || file.used) continue;
          file.used = true;
          ctx.intelligence.blackmailUsed++;
          ctx.persona.influence = SimContext.clamp(ctx.persona.influence + 6, 0, 100);
          ctx.emit(EventTypes.blackmailUsed, data: {'target': file.target});
          ctx.note('The file on the ${file.target.toLowerCase()} was used.');
        }
        return true;
      case 'sweepOffice':
        if (ctx.persona.cash < 2500) return true;
        ctx.persona.cash -= 2500;
        ctx.intelligence.counterIntel = SimContext.clamp(ctx.intelligence.counterIntel + 25, 0, 100);
        ctx.intelligence.exposure = SimContext.clamp(ctx.intelligence.exposure - 10, 0, 100);
        ctx.note('The office was swept. Three bugs were found.');
        return true;
      default:
        return false;
    }
  }
}
