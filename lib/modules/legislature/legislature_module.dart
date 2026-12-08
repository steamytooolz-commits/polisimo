import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../parties/party_state.dart';
import '../persona/persona_state.dart';
import 'legislature_state.dart';

/// Bills, committees, whips, budgets. Bills are the main way the player changes
/// the country, and the main way the country changes its mind about the player.
class LegislatureModule extends SimModule {
  @override
  String get id => 'legislature';

  @override
  int get order => 35;

  @override
  Set<String> get interests => {
        EventTypes.electionHeld,
        EventTypes.promotionGained,
        EventTypes.imprisoned,
        EventTypes.factionSplit,
        EventTypes.coalitionFormed,
        EventTypes.budgetCrisis,
        EventTypes.recessionStarted,
        EventTypes.voteWon,
      };

  @override
  void onTick(SimContext ctx) {
    final house = ctx.legislature;
    house.inSession = true;

    if (ctx.week == 12) _introduceBudget(ctx);
    if (ctx.week % 5 == 0 && house.pending.length < 4) _introduceBill(ctx);

    for (final bill in List<Bill>.from(house.pending)) {
      final age = ctx.tick - bill.introducedTick;
      bill.support = _supportFor(ctx, bill);
      bill.opposition = (ctx.legislature.totalSeats - bill.support).clamp(0, 1000);

      if (bill.playerVote != null && age >= 1 && bill.votedTick == null) {
        bill.votedTick = ctx.tick;
        _resolve(ctx, bill);
      } else if (age >= 4) {
        bill.votedTick = ctx.tick;
        _resolve(ctx, bill);
      }
    }
    house.gridlock = SimContext.clamp(
      house.gridlock + (house.pending.length > 3 ? 2 : -1),
      0,
      100,
    );
  }

  int _supportFor(SimContext ctx, Bill bill) {
    final load = bill.ideologyLoad;
    final target = Ideology(
      economy: load['economy'] ?? 0,
      social: load['social'] ?? 0,
      authority: load['authority'] ?? 0,
      environment: load['environment'] ?? 0,
      nationalism: load['nationalism'] ?? 0,
    );
    var support = 0.0;
    for (final party in ctx.parties.parties) {
      final distance = party.ideology.distanceTo(target);
      final affinity = ((110 - distance) / 110).clamp(0.0, 1.0);
      support += party.seats * affinity;
    }
    if (ctx.persona.office.rank >= 4) support += ctx.persona.influence * 1.5;
    return support.round().clamp(0, ctx.legislature.totalSeats);
  }

  void _resolve(SimContext ctx, Bill bill) {
    final house = ctx.legislature;
    final threshold = house.totalSeats ~/ 2;
    final playerVote = bill.playerVote == null ? 'abstain' : (bill.playerVote == 1 ? 'for' : 'against');

    var support = bill.support;
    if (bill.playerVote == 1) support += (ctx.persona.influence / 1.5).round();
    if (bill.playerVote == -1) support -= 4;
    support += ctx.rng.range(-8, 8);

    final passed = support >= threshold;
    bill.passed = passed;
    bill.failed = !passed;
    bill.support = support.clamp(0, house.totalSeats);
    bill.stage = passed ? 'passed' : 'defeated';

    if (passed) {
      house.billsPassed++;
      house.activeLaws.add(bill.title);
      ctx.legacy.billsPassed++;
      ctx.legacy.score += bill.category == 'budget' ? 6 : 4;
      if (bill.category == 'budget') {
        ctx.emit(EventTypes.budgetPassed, data: {
          'billId': bill.id,
          'tax': bill.effects['econ.tax'] ?? 0,
          'spending': bill.effects['econ.spending'] ?? 0,
        }, because: 'budget vote');
      }
      ctx.emit(EventTypes.billPassed, data: {
        'billId': bill.id,
        'title': bill.title,
        'effects': bill.effects,
        'playerVote': playerVote,
        'support': support,
      }, because: '${bill.title} passed with $support votes');
      ctx.note('${bill.title} passed ($support votes).', cause: 'legislature');
      if (bill.effects['econ.spending'] != null && (bill.effects['econ.spending'] ?? 0) < -3) {
        ctx.emit(EventTypes.austerity, data: {'billId': bill.id});
      }
    } else {
      house.billsBlocked++;
      ctx.emit(EventTypes.billFailed, data: {
        'billId': bill.id,
        'title': bill.title,
        'playerVote': playerVote,
        'support': support,
      }, because: '${bill.title} fell $support to $threshold');
      ctx.note('${bill.title} was defeated ($support to $threshold).', cause: 'legislature');
    }
  }

  void _introduceBudget(SimContext ctx) {
    final eco = ctx.economy;
    final taxChange = eco.debt > 80 ? 2 : (eco.inRecession ? -1 : 0);
    final spendChange = eco.unemployment > 9 ? 3 : -1;
    final bill = Bill(
      id: ctx.newId('bill'),
      title: 'The ${ctx.year} Finance Act',
      summary: 'Sets the national tax rate and departmental spending for the year.',
      sponsor: ctx.parties.playerParty?.name ?? 'Government',
      category: 'budget',
      effects: {'econ.tax': taxChange, 'econ.spending': spendChange},
      ideologyLoad: const {'economy': 10},
      clauses: [
        'Income tax ${taxChange >= 0 ? "rises" : "falls"} by ${taxChange.abs()} points',
        'Departmental spending ${spendChange >= 0 ? "rises" : "falls"} by ${spendChange.abs()} points',
        'Borrowing limits are reset',
      ],
      introducedTick: ctx.tick,
    );
    ctx.legislature.bills.add(bill);
    ctx.emit(EventTypes.billProposed,
        data: {'billId': bill.id, 'title': bill.title, 'category': 'budget'});
  }

  void _introduceBill(SimContext ctx) {
    final template = ctx.rng.pick(_templates);
    final bill = Bill(
      id: ctx.newId('bill'),
      title: template.title,
      summary: template.summary,
      sponsor: _sponsor(ctx),
      category: template.category,
      effects: Map<String, int>.from(template.effects),
      ideologyLoad: Map<String, int>.from(template.ideology),
      clauses: List<String>.from(template.clauses),
      introducedTick: ctx.tick,
      support: 0,
    );
    ctx.legislature.bills.add(bill);
    ctx.emit(EventTypes.billProposed, data: {'billId': bill.id, 'title': bill.title});
    if (ctx.persona.office.rank >= 4) {
      ctx.note('A new bill is on the order paper: ${bill.title}.');
    }
  }

  String _sponsor(SimContext ctx) {
    final party = ctx.parties.playerParty;
    if (party != null && ctx.persona.office.rank >= 5) return ctx.persona.name;
    return party?.name ?? 'Government';
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    switch (event.type) {
      case EventTypes.electionHeld:
        final seats = event.data['seatsByParty'];
        if (seats is Map) {
          final total = seats.values.fold<int>(0, (a, b) => a + (b as num).toInt());
          ctx.legislature.totalSeats = total == 0 ? ctx.legislature.totalSeats : total;
        }
      case EventTypes.imprisoned:
        for (final bill in ctx.legislature.pending) {
          if (bill.sponsor == ctx.persona.name) bill.failed = true;
        }
      case EventTypes.voteWon:
        final pending = ctx.legislature.pending;
        if (pending.isNotEmpty) {
          final bill = pending.first;
          bill.support = SimContext.clamp(
            bill.support + event.n('support').toInt(),
            0,
            ctx.legislature.totalSeats,
          );
          ctx.note('Support for ${bill.title} grew by ${event.n('support').toInt()} votes.');
        }
      case EventTypes.recessionStarted:
        ctx.legislature.gridlock = SimContext.clamp(ctx.legislature.gridlock + 6, 0, 100);
      case EventTypes.coalitionFormed:
        ctx.legislature.gridlock = SimContext.clamp(ctx.legislature.gridlock - 12, 0, 100);
      default:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'voteBill':
        final id = args['billId'] as String?;
        final vote = args['vote'] as String? ?? 'abstain';
        for (final bill in ctx.legislature.bills) {
          if (bill.id != id || bill.resolved) continue;
          bill.playerVote = vote == 'for' ? 1 : (vote == 'against' ? -1 : 0);
          bill.votedTick = null;
          ctx.note('You voted ${bill.playerVote == 1 ? "for" : bill.playerVote == -1 ? "against" : "abstain"} on ${bill.title}.');
        }
        return true;
      case 'amendBill':
        final id = args['billId'] as String?;
        if (ctx.persona.influence < 3) return true;
        for (final bill in ctx.legislature.bills) {
          if (bill.id != id || bill.resolved) continue;
          ctx.persona.influence -= 3;
          bill.clauses.add('Amended in committee at your insistence');
          bill.effects.updateAll((_, value) => (value * 0.7).round());
          bill.ideologyLoad.updateAll((_, value) => (value * 0.7).round());
          ctx.emit(EventTypes.billAmended, data: {'billId': bill.id, 'title': bill.title});
          ctx.note('You watered down ${bill.title} in committee.', cause: 'amendment');
        }
        return true;
      case 'whipVote':
        final id = args['billId'] as String?;
        if (ctx.persona.influence < 2) return true;
        for (final bill in ctx.legislature.bills) {
          if (bill.id != id || bill.resolved) continue;
          ctx.persona.influence -= 2;
          bill.support = SimContext.clamp(bill.support + 10, 0, ctx.legislature.totalSeats);
          ctx.emit(EventTypes.whipIssued, data: {'billId': bill.id});
          ctx.note('Whips were sent out for ${bill.title}.');
        }
        return true;
      default:
        return false;
    }
  }
}

class _BillTemplate {
  final String title;
  final String summary;
  final String category;
  final Map<String, int> effects;
  final Map<String, int> ideology;
  final List<String> clauses;

  const _BillTemplate(
    this.title,
    this.summary,
    this.category,
    this.effects,
    this.ideology, [
    this.clauses = const [],
  ]);
}

const List<_BillTemplate> _templates = [
  _BillTemplate(
    'Public Housing Act',
    'Funds 40,000 new social homes over four years.',
    'welfare',
    {'econ.spending': 8, 'econ.unemployment': -3, 'p.approval': 3},
    {'economy': -45, 'social': -20},
    ['Housing bonds issued', 'Rent caps in urban districts'],
  ),
  _BillTemplate(
    'Enterprise Tax Relief Bill',
    'Cuts corporation tax and deregulates small business.',
    'economy',
    {'econ.tax': -6, 'econ.growth': 5, 'econ.debt': 4},
    {'economy': 55, 'authority': -10},
    ['Corporation tax down six points', 'Simplified planning rules'],
  ),
  _BillTemplate(
    'National Health Funding Act',
    'Increases hospital spending and staff pay.',
    'health',
    {'econ.spending': 7, 'p.approval': 4, 'econ.debt': 2},
    {'economy': -30, 'social': -15},
    ['Nurse pay review', 'New elective hubs'],
  ),
  _BillTemplate(
    'Border Security Bill',
    'Expands border enforcement and detention capacity.',
    'security',
    {'sec.safety': 6, 'sec.unrest': 4, 'media.press': 3},
    {'authority': 45, 'nationalism': 55, 'social': 30},
    ['New detention centres', 'Fast-track deportation orders'],
  ),
  _BillTemplate(
    'Climate Transition Act',
    'Phases out coal and subsidises renewables.',
    'environment',
    {'econ.spending': 5, 'econ.inflation': 2, 'p.approval': 2},
    {'environment': 75, 'economy': -25},
    ['Coal phase-out by 2040', 'Green investment bank'],
  ),
  _BillTemplate(
    'Trade Union Rights Bill',
    'Restores sectoral bargaining and strike protections.',
    'labour',
    {'econ.spending': 3, 'econ.unemployment': 2, 'sec.unrest': -6},
    {'economy': -55, 'social': -25},
    ['Sectoral bargaining restored', 'Ballot thresholds lowered'],
  ),
  _BillTemplate(
    'Police Powers Bill',
    'Extends stop and search and pre-charge detention.',
    'security',
    {'sec.safety': 8, 'sec.unrest': 7, 'p.notoriety': 2},
    {'authority': 60, 'social': 25},
    ['Pre-charge detention to 28 days', 'Expanded stop and search'],
  ),
  _BillTemplate(
    'Education Reform Bill',
    'Raises teacher pay and caps class sizes.',
    'education',
    {'econ.spending': 6, 'p.approval': 2, 'p.fame': 1},
    {'economy': -20, 'social': -10},
    ['Class size cap at 26', 'Teacher pay uplift'],
  ),
  _BillTemplate(
    'Anti-Corruption Commission Bill',
    'Creates an independent body with subpoena powers.',
    'integrity',
    {'p.approval': 5, 'corr.suspicion': 6, 'patron.cronyism': -5},
    {'authority': 20, 'social': -10},
    ['Independent commissioners', 'Mandatory asset declarations'],
  ),
  _BillTemplate(
    'Surveillance Modernisation Bill',
    'Legalises bulk data retention and hacking powers.',
    'security',
    {'intel.assets': 2, 'sec.terror': -6, 'p.approval': -3},
    {'authority': 65, 'social': 10},
    ['Bulk metadata retention', 'Warrantless network exploitation'],
  ),
  _BillTemplate(
    'Pension Guarantee Bill',
    'Protects the state pension and raises contributions.',
    'welfare',
    {'econ.spending': 4, 'econ.tax': 3, 'p.approval': 3},
    {'economy': -25, 'social': 10},
    ['Triple lock written into law', 'Employer contributions up'],
  ),
  _BillTemplate(
    'Immigration Points System Bill',
    'Tightens work visas and caps family reunification.',
    'immigration',
    {'econ.growth': -2, 'media.press': 4, 'sec.unrest': 2},
    {'nationalism': 60, 'authority': 30, 'social': 25},
    ['Salary threshold raised', 'Annual cap set'],
  ),
];
