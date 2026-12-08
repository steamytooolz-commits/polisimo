import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';

/// Neighbours, trade, sanctions and war. Diplomacy sets the weather for the
/// economy and for the security services.
class DiplomacyModule extends SimModule {
  @override
  String get id => 'diplomacy';

  @override
  int get order => 60;

  @override
  Set<String> get interests => {
        EventTypes.electionWon,
        EventTypes.scandalExposed,
        EventTypes.terrorAttack,
        EventTypes.coupAttempted,
        EventTypes.sanctionImposed,
        EventTypes.warDeclared,
        EventTypes.billPassed,
        EventTypes.summitHeld,
      };

  @override
  void onTick(SimContext ctx) {
    final dip = ctx.diplomacy;
    for (final country in dip.countries) {
      if (country.atWar) {
        country.relation = SimContext.clamp(country.relation - 1, -100, 100);
        country.trade = (country.trade - 1).clamp(0, 100);
        dip.reputation = SimContext.clamp(dip.reputation - 1, 0, 100);
      } else {
        final drift = country.sanctioned ? -1 : (ctx.rng.chance(0.5) ? 1 : -1);
        country.relation = SimContext.clamp(country.relation + drift, -100, 100);
        final tradeDelta = country.relation > 20 ? 1 : 0;
        country.trade = (country.trade + tradeDelta).clamp(0, 100).toInt();
      }
      if (country.relation < -60 && !country.sanctioned && ctx.rng.chance(0.02)) {
        country.sanctioned = true;
        ctx.emit(EventTypes.sanctionImposed,
            data: {'countryId': country.id, 'name': country.name});
        ctx.note('${country.name} imposed sanctions.', cause: 'relations collapsed');
      }
      if (country.relation < -85 && !country.atWar && ctx.rng.chance(0.01)) {
        country.atWar = true;
        ctx.emit(EventTypes.warDeclared,
            data: {'countryId': country.id, 'name': country.name});
        ctx.note('War with ${country.name}.', cause: 'relations at ${country.relation}');
      }
      if (country.atWar && country.relation > 10 && ctx.rng.chance(0.015)) {
        country.atWar = false;
        ctx.emit(EventTypes.diplomacyShift,
            data: {'countryId': country.id, 'name': country.name, 'peace': true});
        ctx.note('A ceasefire with ${country.name}.');
      }
    }

    if (ctx.week % 14 == 0) _summitCard(ctx);
  }

  void _summitCard(SimContext ctx) {
    final peer = ctx.rng.pickOrNull(ctx.diplomacy.countries);
    if (peer == null) return;
    final id = 'dip_${ctx.tick}';
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'world',
      title: 'Summit with ${peer.name}',
      body: 'The foreign ministry wants a photograph and a communique. '
          '${peer.name} wants a concession you have not been authorised to give.',
      expiresTick: ctx.tick + 3,
      options: [
        CardOption(
          id: 'conciliate',
          label: 'Give the concession',
          hint: 'Relations up, reputation down at home.',
          outcome: 'The communique was warm. The tabloids called it a surrender.',
          deltas: {'dip.reputation': 4, 'p.approval': -2},
          emits: [
            {'type': EventTypes.summitHeld, 'countryId': peer.id, 'gain': 18},
          ],
        ),
        CardOption(
          id: 'firm',
          label: 'Refuse, politely',
          hint: 'Home applause, foreign chill.',
          outcome: 'You stood firm. The handshake was noticeably shorter.',
          deltas: {'p.approval': 2, 'dip.reputation': -2},
          emits: [
            {'type': EventTypes.summitHeld, 'countryId': peer.id, 'gain': -12},
          ],
        ),
        CardOption(
          id: 'trade',
          label: 'Offer a trade deal instead',
          hint: 'Costs political capital, boosts growth.',
          outcome: 'A trade annex was signed. Somebody will complain about fishing.',
          deltas: {'p.influence': -2, 'econ.growth': 2, 'dip.reputation': 2},
          emits: [
            {'type': EventTypes.summitHeld, 'countryId': peer.id, 'gain': 8, 'trade': true},
          ],
          requires: const {'influence': 1},
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final dip = ctx.diplomacy;
    switch (event.type) {
      case EventTypes.electionWon:
        dip.reputation = SimContext.clamp(dip.reputation + 3, 0, 100);
      case EventTypes.scandalExposed:
        dip.reputation = SimContext.clamp(dip.reputation - event.n('severity') ~/ 12, 0, 100);
      case EventTypes.terrorAttack:
        dip.reputation = SimContext.clamp(dip.reputation - 2, 0, 100);
      case EventTypes.coupAttempted:
        for (final c in dip.countries) {
          c.relation = SimContext.clamp(c.relation - 15, -100, 100);
        }
      case EventTypes.summitHeld:
        final country = dip.byId(event.str('countryId'));
        if (country != null) {
          country.relation = (country.relation + event.n('gain').toInt()).clamp(-100, 100);
          if (event.flag('trade')) country.trade = (country.trade + 10).clamp(0, 100).toInt();
        }
      case EventTypes.sanctionImposed:
        dip.reputation = SimContext.clamp(dip.reputation - 4, 0, 100);
      default:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'summitHeld':
        final country = ctx.diplomacy.byId(args['countryId'] as String? ?? '');
        if (country == null) return true;
        final gain = (args['gain'] as num?)?.toInt() ?? 10;
        country.relation = SimContext.clamp(country.relation + gain, -100, 100);
        if (args['trade'] == true) country.trade = (country.trade + 10).clamp(0, 100).toInt();
        ctx.diplomacy.summitCount++;
        return true;
      case 'liftSanctions':
        final country = ctx.diplomacy.byId(args['countryId'] as String? ?? '');
        if (country == null || !country.sanctioned) return true;
        country.sanctioned = false;
        country.relation = SimContext.clamp(country.relation + 20, -100, 100);
        ctx.persona.approval = SimContext.clamp(ctx.persona.approval - 2, 0, 100);
        ctx.note('Sanctions on ${country.name} were lifted.');
        return true;
      case 'declareWar':
        final country = ctx.diplomacy.byId(args['countryId'] as String? ?? '');
        if (country == null || country.atWar) return true;
        if (ctx.persona.influence < 5) return true;
        ctx.persona.influence -= 5;
        country.atWar = true;
        country.relation = -100;
        ctx.emit(EventTypes.warDeclared, data: {'countryId': country.id, 'name': country.name});
        return true;
      default:
        return false;
    }
  }
}
