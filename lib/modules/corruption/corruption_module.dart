import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/difficulty.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'corruption_state.dart';

/// Bribes, kickbacks, prosecutors and prison.
///
/// Every envelope is recorded; the ledger is what a prosecutor eventually
/// reads out in court. Nothing here punishes the player directly: it publishes
/// investigation events and the rest of the world reacts.
class CorruptionModule extends SimModule {
  @override
  String get id => 'corruption';

  @override
  int get order => 50;

  @override
  Set<String> get interests => {
        EventTypes.bribeAccepted,
        EventTypes.appointed,
        EventTypes.scandalExposed,
        EventTypes.electionWon,
        EventTypes.promotionGained,
        EventTypes.imprisoned,
        EventTypes.billPassed,
        EventTypes.blackmailUsed,
      };

  @override
  void onTick(SimContext ctx) {
    final c = ctx.corruption;
    final p = ctx.persona;

    final drift = (p.criminalRecord / 40 + c.ledgers.length * 0.4 -
            (c.investigationStage == 'none' ? 0.6 : 0))
        .round();
    c.suspicion = SimContext.clamp(c.suspicion + drift, 0, 100);

    if (c.underInvestigation) {
      c.prosecutorHeat = SimContext.clamp(c.prosecutorHeat + 1, 0, 100);
      _advanceCase(ctx);
    } else if (c.suspicion > 55 && p.office.rank >= Office.councillor.rank) {
      c.prosecutorHeat = SimContext.clamp(c.prosecutorHeat + 2, 0, 100);
      if (c.prosecutorHeat > 60 || ctx.rng.chance(0.02)) {
        _openCase(ctx);
      }
    }

    if (p.office.rank >= 2 && ctx.week % 9 == 0) _offerEnvelope(ctx);
  }

  void _openCase(SimContext ctx) {
    final c = ctx.corruption;
    c.investigationStage = 'probe';
    c.evidence = (5 + c.ledgers.where((b) => !b.exposed).length * 8).clamp(0, 90);
    ctx.emit(EventTypes.investigationOpened, data: {'evidence': c.evidence});
    ctx.note('A prosecutor has opened a file on you.', cause: 'suspicion ${c.suspicion}');
  }

  void _advanceCase(SimContext ctx) {
    final c = ctx.corruption;
    switch (c.investigationStage) {
      case 'probe':
        c.evidence = SimContext.clamp(c.evidence + ctx.rng.range(1, 4), 0, 100);
        if (c.evidence > 45) {
          c.investigationStage = 'charged';
          ctx.emit(EventTypes.investigationOpened, data: {'stage': 'charged'});
          ctx.note('You have been charged.', cause: 'evidence ${c.evidence}');
        }
      case 'charged':
        c.evidence = SimContext.clamp(c.evidence + ctx.rng.range(1, 3), 0, 100);
        if (ctx.rng.chance(0.08)) {
          c.investigationStage = 'trial';
          _tryVerdict(ctx);
        }
      default:
        break;
    }
  }

  void _tryVerdict(SimContext ctx) {
    final c = ctx.corruption;
    final defence = ctx.persona.charisma ~/ 3 + ctx.persona.influence ~/ 2 +
        ctx.intelligence.assets * 2 +
        (ctx.persona.cash > 50000 ? 8 : 0);
    final score = c.evidence + ctx.rng.range(-10, 10) - defence;
    final guilty = score > 35;
    c.convicted = guilty;
    c.investigationStage = guilty ? 'convicted' : 'none';
    if (guilty) {
      final weeks = (26 + c.evidence).clamp(26, 260);
      c.sentenceWeeks = weeks;
      for (final record in c.ledgers) {
        record.exposed = true;
      }
      ctx.emit(EventTypes.trialVerdict, data: {'guilty': true, 'evidence': c.evidence});
      ctx.emit(EventTypes.imprisoned, data: {'weeks': weeks}, because: 'convicted on ${c.evidence} evidence');
      ctx.legacy.score -= 25;
      ctx.note('Guilty. Sentence: ${(weeks / 52).toStringAsFixed(1)} years.', cause: 'trial verdict');
    } else {
      c.suspicion = 25;
      c.prosecutorHeat = 10;
      c.evidence = 0;
      ctx.emit(EventTypes.trialVerdict, data: {'guilty': false, 'evidence': c.evidence});
      ctx.note('Acquitted. You walked out into a wall of cameras.', cause: 'trial verdict');
    }
  }

  void _offerEnvelope(SimContext ctx) {
    final id = 'bribe_${ctx.tick}';
    final int amount =
        ((1200 + ctx.rng.range(0, 30) * 400) * ctx.state.difficulty.cashMultiplier).round();
    final donor = ctx.rng.pick(
        const ['Halvern Construction', 'Meridian Property', 'Northbridge Logistics', 'Vega Mining']);
    final purpose = ctx.rng.pick(const ['planning permission', 'a procurement contract', 'tax relief']);
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: '$donor would like a meeting',
      body: 'A consultant slides an envelope across the table and mentions $purpose. '
          'There is \$$amount in it, cash, no receipt.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'accept',
          label: 'Take it',
          hint: 'Cash now, suspicion later.',
          outcome: 'You took the envelope. The consultant smiled like a man taking notes.',
          deltas: {'p.cash': amount, 'corr.suspicion': 12, 'corr.slush': amount, 'p.integrity': -5},
          emits: [
            {
              'type': EventTypes.bribeAccepted,
              'donor': donor,
              'amount': amount,
              'purpose': purpose,
            },
          ],
        ),
        const CardOption(
          id: 'refuse',
          label: 'Refuse, and say why',
          hint: 'Integrity up, the donor remembers.',
          outcome: 'You pushed it back. Word got round that you are difficult.',
          deltas: {'p.integrity': 4, 'p.approval': 1, 'corr.suspicion': -4},
          emits: [
            {'type': EventTypes.bribeRefused, 'informant': true},
          ],
        ),
        CardOption(
          id: 'report',
          label: 'Report the donor',
          hint: 'Clean, but you make an enemy.',
          outcome: 'You called the ethics commissioner. The donor called his lawyer.',
          deltas: {'p.integrity': 6, 'p.approval': 2, 'p.influence': -2, 'corr.suspicion': -8},
          emits: [
            {'type': EventTypes.investigationOpened, 'target': donor, 'evidence': 10},
          ],
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final c = ctx.corruption;
    switch (event.type) {
      case EventTypes.bribeAccepted:
        c.ledgers.add(BribeRecord(
          id: ctx.newId('bribe'),
          donor: event.str('donor'),
          amount: event.n('amount').toInt(),
          tick: ctx.tick,
          purpose: event.str('purpose'),
        ));
        c.slushFund += event.n('amount').toInt();
        c.suspicion = SimContext.clamp(c.suspicion + 6, 0, 100);
      case EventTypes.scandalExposed:
        c.suspicion = SimContext.clamp(c.suspicion + event.n('severity') ~/ 5, 0, 100);
      case EventTypes.appointed:
        if (event.n('crony') == 1) {
          c.suspicion = SimContext.clamp(c.suspicion + 4, 0, 100);
        }
      case EventTypes.billPassed:
        if (event.str('title').contains('Anti-Corruption')) {
          c.suspicion = SimContext.clamp(c.suspicion + 10, 0, 100);
        }
      case EventTypes.blackmailUsed:
        c.suspicion = SimContext.clamp(c.suspicion + 3, 0, 100);
      case EventTypes.electionWon:
        c.suspicion = SimContext.clamp(c.suspicion - 2, 0, 100);
      case EventTypes.imprisoned:
        c.investigationStage = 'convicted';
      default:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'settleCase':
        if (ctx.persona.cash < 20000) return true;
        ctx.persona.cash -= 20000;
        ctx.corruption.evidence = SimContext.clamp(ctx.corruption.evidence - 18, 0, 100);
        ctx.corruption.suspicion = SimContext.clamp(ctx.corruption.suspicion - 6, 0, 100);
        ctx.note('A lawyer was paid \$20,000. The file got thinner.');
        return true;
      case 'launder':
        if (ctx.corruption.slushFund < 5000) return true;
        final amount = ctx.corruption.slushFund;
        ctx.corruption.slushFund = 0;
        ctx.persona.assets += (amount * 0.7).round();
        ctx.corruption.suspicion = SimContext.clamp(ctx.corruption.suspicion + 5, 0, 100);
        ctx.note('Funds were quietly moved into property.');
        return true;
      default:
        return false;
    }
  }
}
