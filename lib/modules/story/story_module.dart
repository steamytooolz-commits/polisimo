import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../../data/decision_deck.dart';
import '../persona/persona_state.dart';

/// Serves the authored dilemma deck.
///
/// Each card is offered once per career, filtered by the office the player holds
/// and the perks they have taken, so the same seed produces different weeks for
/// a councillor and a minister.
class StoryModule extends SimModule {
  @override
  String get id => 'story';

  @override
  int get order => 60;

  @override
  Set<String> get interests => {EventTypes.skillLearned};

  @override
  void onTick(SimContext ctx) {
    if (ctx.tick < 10) return;
    if (ctx.week % 4 != 2) return;
    if (ctx.state.pendingCards.length >= 3) return;
    _offer(ctx);
  }

  void _offer(SimContext ctx) {
    final rank = ctx.persona.office.rank;
    final inCampaign = ctx.state.clock.isCampaignSeason || ctx.campaign.active;
    final eligible = <StoryCard>[];
    for (final card in storyDeck) {
      if (ctx.state.storySeen.contains(card.id)) continue;
      if (rank < card.minRank || rank > card.maxRank) continue;
      if (card.season == 'campaign' && !inCampaign) continue;
      if (card.perk != null && !ctx.persona.perks.contains(card.perk)) continue;
      if (!card.eligible(ctx)) continue;
      eligible.add(card);
    }
    if (eligible.isEmpty) return;
    final card = ctx.rng.pick(eligible);
    ctx.state.storySeen.add(card.id);
    ctx.offerCard(card.build(ctx));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    if (event.type == EventTypes.skillLearned) {
      ctx.note('New perk: ${event.str('name')}. It will change what the world offers you.');
    }
  }
}
