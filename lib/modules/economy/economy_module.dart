import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';

/// The macroeconomy. It is deliberately a feedback machine: spending and tax
/// from bills move growth, growth moves unemployment, unemployment moves
/// unrest, and all of it moves elections and approval elsewhere.
class EconomyModule extends SimModule {
  @override
  String get id => 'economy';

  @override
  int get order => 40;

  @override
  Set<String> get interests => {
        EventTypes.billPassed,
        EventTypes.budgetPassed,
        EventTypes.taxChanged,
        EventTypes.warDeclared,
        EventTypes.sanctionImposed,
        EventTypes.riotBrokeOut,
        EventTypes.strikeStarted,
        EventTypes.austerity,
        EventTypes.promotionGained,
      };

  @override
  void onTick(SimContext ctx) {
    final eco = ctx.economy;
    final noise = ctx.rng.gaussian(0, 0.28);

    final fiscalDrag = (eco.taxRate - 38) * 0.09 + (40 - eco.spending) * 0.06;
    final targetGrowth = (2.1 - (eco.unemployment - 5.5) * 0.32 - fiscalDrag + noise)
        .clamp(-7.0, 8.5);
    eco.growth = eco.growth + (targetGrowth - eco.growth) * 0.16;

    final targetUnemployment = (5.4 - eco.growth * 0.55).clamp(1.5, 28.0);
    eco.unemployment = (eco.unemployment + (targetUnemployment - eco.unemployment) * 0.05)
        .clamp(1.0, 32.0);

    final targetInflation =
        (1.9 + (eco.spending - eco.taxRate) * 0.11 + (eco.growth - 2) * 0.18).clamp(-3.0, 26.0);
    eco.inflation = (eco.inflation + (targetInflation - eco.inflation) * 0.09).clamp(-5.0, 30.0);

    eco.interestRate = (eco.inflation + 1.4).clamp(0.0, 25.0);
    final deficit = eco.spending - eco.taxRate;
    eco.debt = (eco.debt + deficit * 0.05 + eco.interestRate * 0.008).clamp(0.0, 300.0);
    eco.gdp = (eco.gdp * (1 + eco.growth / 5200)).clamp(100.0, 100000.0);

    if (ctx.week % 4 == 0) {
      eco.growthHistory.add(double.parse(eco.growth.toStringAsFixed(2)));
      eco.approvalHistory.add(ctx.persona.approval.toDouble());
      if (eco.growthHistory.length > 80) eco.growthHistory.removeAt(0);
      if (eco.approvalHistory.length > 80) eco.approvalHistory.removeAt(0);
    }

    _cycle(ctx);

    if (eco.debt > 160 && ctx.week % 8 == 0) {
      ctx.emit(EventTypes.budgetCrisis, data: {'debt': eco.debt});
      ctx.note('Bond markets are pricing you as a risk.', cause: 'debt at ${eco.debt.toStringAsFixed(0)}%');
    }
    if (eco.austerityWeeks > 0) eco.austerityWeeks--;

    _offerMemo(ctx);
  }

  void _cycle(SimContext ctx) {
    final eco = ctx.economy;
    if (!eco.inRecession && eco.growth < 0.0) {
      eco.recessionWeeks++;
      if (eco.recessionWeeks >= 2) {
        eco.inRecession = true;
        eco.boom = false;
        ctx.emit(EventTypes.recessionStarted, data: {'growth': eco.growth});
        ctx.note('Recession. Two quarters of contraction and the word is everywhere.',
            cause: 'growth turned negative');
      }
    } else if (eco.inRecession) {
      if (eco.growth > 1.2) {
        eco.inRecession = false;
        eco.recessionWeeks = 0;
        ctx.emit(EventTypes.recessionEnded, data: {'growth': eco.growth});
        ctx.note('The recession is technically over. It does not feel over.');
      }
    } else {
      eco.recessionWeeks = 0;
    }

    if (!eco.inRecession && eco.growth > 4.2 && !eco.boom) {
      eco.boom = true;
      ctx.emit(EventTypes.boomStarted, data: {'growth': eco.growth});
      ctx.note('A boom. Everyone is a genius, including you.');
    } else if (eco.boom && eco.growth < 2.5) {
      eco.boom = false;
    }
  }

  void _offerMemo(SimContext ctx) {
    if (ctx.persona.office.rank < Office.minister.rank) return;
    if (ctx.week % 11 != 0) return;
    final eco = ctx.economy;
    final id = 'econ_${ctx.tick}';
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: 'Treasury memo',
      body: 'Growth is ${eco.growth.toStringAsFixed(1)}%, inflation '
          '${eco.inflation.toStringAsFixed(1)}%, unemployment '
          '${eco.unemployment.toStringAsFixed(1)}%. Borrowing costs are '
          '${eco.interestRate.toStringAsFixed(1)}%. The permanent secretary wants a decision '
          'before the markets open.',
      expiresTick: ctx.tick + 3,
      options: [
        const CardOption(
          id: 'stimulus',
          label: 'Stimulate',
          hint: 'Spending up, growth up, debt up.',
          outcome: 'You spent. Growth ticked up and so did the deficit.',
          deltas: {'econ.spending': 6, 'econ.growth': 4, 'econ.debt': 5, 'p.approval': 2},
        ),
        const CardOption(
          id: 'hike',
          label: 'Raise rates',
          hint: 'Inflation down, unemployment up.',
          outcome: 'Borrowing costs rose. Savers thanked you; builders did not.',
          deltas: {'econ.inflation': -4, 'econ.unemployment': 3, 'econ.growth': -3},
        ),
        const CardOption(
          id: 'nothing',
          label: 'Do nothing, brief the press',
          hint: 'Safe. Markets may notice.',
          outcome: 'You held steady and leaked a reassuring line to the wires.',
          deltas: {'media.press': 1, 'econ.growth': -1},
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final eco = ctx.economy;
    switch (event.type) {
      case EventTypes.billPassed:
        final effects = event.data['effects'];
        if (effects is Map) {
          effects.forEach((key, value) {
            if (key is! String || value is! num) return;
            final v = value.toInt();
            switch (key) {
              case 'econ.spending':
                eco.spending = (eco.spending + v).clamp(5.0, 75.0);
              case 'econ.tax':
                eco.taxRate = (eco.taxRate + v).clamp(5.0, 75.0);
              case 'econ.growth':
                eco.growth = (eco.growth + v * 0.35).clamp(-12.0, 12.0);
              case 'econ.unemployment':
                eco.unemployment = (eco.unemployment + v * 0.3).clamp(1.0, 32.0);
              case 'econ.inflation':
                eco.inflation = (eco.inflation + v * 0.3).clamp(-5.0, 30.0);
              case 'econ.debt':
                eco.debt = (eco.debt + v * 0.8).clamp(0.0, 300.0);
            }
          });
        }
      case EventTypes.budgetPassed:
        ctx.note('The finance act cleared the house. The numbers are now the law.');
      case EventTypes.warDeclared:
        eco.spending = (eco.spending + 4).clamp(5.0, 75.0);
        eco.growth = (eco.growth - 1.5).clamp(-12.0, 12.0);
        eco.inflation = (eco.inflation + 2).clamp(-5.0, 30.0);
      case EventTypes.sanctionImposed:
        eco.growth = (eco.growth - 1.2).clamp(-12.0, 12.0);
        eco.unemployment = (eco.unemployment + 0.6).clamp(1.0, 32.0);
      case EventTypes.riotBrokeOut:
      case EventTypes.strikeStarted:
        eco.growth = (eco.growth - 0.5).clamp(-12.0, 12.0);
        eco.inflation = (eco.inflation + 0.4).clamp(-5.0, 30.0);
      case EventTypes.austerity:
        eco.austerityWeeks = 26;
      case EventTypes.promotionGained:
        if (event.str('to') == 'minister' && ctx.persona.office == Office.minister) {
          ctx.note('You inherited a department and a spreadsheet that does not balance.');
        }
      default:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    if (action != 'setRate') return false;
    final rate = (args['rate'] as num?)?.toDouble();
    if (rate == null) return true;
    final before = ctx.economy.interestRate;
    ctx.economy.interestRate = rate.clamp(0.0, 25.0);
    ctx.note('You moved the policy rate from '
        '${before.toStringAsFixed(1)}% to ${rate.toStringAsFixed(1)}%.');
    return true;
  }
}
