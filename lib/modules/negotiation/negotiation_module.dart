import '../../core/bus/sim_event.dart';
import '../../core/module.dart';

/// The negotiation minigame.
///
/// Pure arithmetic with a seeded roll: leverage is built from charisma,
/// deal-making skill, intelligence files and how well the player's network is
/// holding together. Nothing here touches another module directly; the result
/// is published as events the others act on.
class NegotiationModule extends SimModule {
  @override
  String get id => 'negotiation';

  @override
  int get order => 80;

  static const int influenceCost = 2;

  @override
  void onTick(SimContext ctx) {
    // Negotiation is player-driven; the tick only lets promises go stale.
  }

  /// Deterministic scoring helper, exposed for tests.
  static NegotiationOutcome resolve({
    required int charisma,
    required int dealSkill,
    required int leverage,
    required int difficulty,
    required int luck,
  }) {
    final score = (charisma * 0.35 + dealSkill * 0.55 + leverage * 0.5 + luck).round();
    return NegotiationOutcome(success: score >= difficulty, score: score);
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    if (action != 'negotiate') return false;
    final ask = args['ask'] as String? ?? 'vote';
    final give = args['give'] as String? ?? 'influence';
    final p = ctx.persona;

    switch (give) {
      case 'influence':
        if (p.influence < influenceCost) {
          ctx.note('You had no political capital to spend on the deal.');
          return true;
        }
        p.influence -= influenceCost;
      case 'cash':
        if (p.cash < 1500) {
          ctx.note('You could not cover the drinks, let alone the deal.');
          return true;
        }
        p.cash -= 1500;
      case 'promise':
        p.integrity = SimContext.clamp(p.integrity - 2, 0, 100);
        ctx.parties.promises.add('A promise made in ${ctx.year}');
      default:
        break;
    }

    final leverage = ctx.intelligence.totalLeverage ~/ 4 +
        ctx.relationships.networkStrength ~/ 3 +
        ctx.parties.standing ~/ 4;
    final outcome = resolve(
      charisma: p.charisma,
      dealSkill: p.skill('dealMaking'),
      leverage: leverage,
      difficulty: 46,
      luck: ctx.rng.range(-12, 12),
    );

    if (outcome.success) {
      switch (ask) {
        case 'funds':
          final donation = 2500 + ctx.rng.range(0, 5000);
          p.cash += donation;
          ctx.note('A donor agreed to \$donation after a very agreeable lunch.',
              cause: 'successful negotiation');
          ctx.emit(EventTypes.dealStruck, data: {'ask': 'funds', 'amount': donation});
        case 'nomination':
          ctx.parties.primarySupport = SimContext.clamp(ctx.parties.primarySupport + 9, 0, 100);
          ctx.note('A faction promised its support in the next ballot.',
              cause: 'successful negotiation');
          ctx.emit(EventTypes.dealStruck, data: {'ask': 'nomination'});
        default:
          ctx.emit(EventTypes.voteWon, data: {'support': 12, 'source': 'negotiation'});
          ctx.note('A wavering bloc agreed to vote with you.', cause: 'successful negotiation');
      }
      p.influence = SimContext.clamp(p.influence + 1, 0, 100);
    } else {
      ctx.parties.standing = SimContext.clamp(ctx.parties.standing - 3, 0, 100);
      p.stress = SimContext.clamp(p.stress + 4, 0, 100);
      ctx.emit(EventTypes.voteLost, data: {'reason': 'negotiation failed'});
      ctx.note('The offer was refused, and the room enjoyed watching.',
          cause: 'negotiation score ${outcome.score} needed 46');
    }
    return true;
  }
}

class NegotiationOutcome {
  final bool success;
  final int score;

  const NegotiationOutcome({required this.success, required this.score});
}
