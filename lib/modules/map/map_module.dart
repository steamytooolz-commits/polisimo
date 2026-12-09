import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import 'map_state.dart';

/// The country as a living map. Wards change hands at elections, in campaigns
/// and slowly as the country ages. Every change keeps the reason it happened.
class MapModule extends SimModule {
  @override
  String get id => 'map';

  @override
  int get order => 36;

  @override
  Set<String> get interests => {
        EventTypes.campaignFinished,
        EventTypes.electionHeld,
        EventTypes.byElectionCalled,
      };

  static const _regionNames = [
    'Capital District',
    'Northern Belt',
    'Coastal Cities',
    'Rural Heartland',
    'Border Province',
  ];

  @override
  void onTick(SimContext ctx) {
    final map = ctx.state.map;
    if (map.regions.isEmpty) _build(ctx);
    if (ctx.week == 1 && map.lastDriftYear != ctx.year) {
      map.lastDriftYear = ctx.year;
      _drift(ctx);
    }
  }

  void _build(SimContext ctx) {
    final map = ctx.state.map;
    final wards = ctx.campaign.wards;
    final regions = <MapRegion>[];
    for (var r = 0; r < _regionNames.length; r++) {
      regions.add(MapRegion(
        id: 'region_${r + 1}',
        name: _regionNames[r],
        population: 90000 + ctx.rng.range(0, 90000),
        medianAge: 34 + ctx.rng.range(0, 12),
        urbanShare: r == 0 || r == 2 ? 78 : 48,
      ));
    }
    for (var i = 0; i < wards.length; i++) {
      final ward = wards[i];
      final region = regions[i % regions.length];
      region.wards.add(MapWard(
        id: ward.id,
        name: ward.name,
        regionId: region.id,
        ownerPartyId: ward.incumbentPartyId,
        margin: (ward.incumbency + 2).clamp(1, 30),
        turnout: ward.turnout,
        population: ward.size,
        medianAge: region.medianAge + ctx.rng.range(-4, 4),
        history: [
          MapFlip(
            year: ctx.year,
            week: ctx.week,
            fromPartyId: ward.incumbentPartyId,
            toPartyId: ward.incumbentPartyId,
            reason: 'Held at the last local count.',
          ),
        ],
      ));
    }
    map.regions = regions;
  }

  void _drift(SimContext ctx) {
    final map = ctx.state.map;
    for (final region in map.regions) {
      region.population = (region.population * (0.995 + ctx.rng.nextDouble() * 0.02)).round();
      region.medianAge = SimContext.clamp(region.medianAge + ctx.rng.range(0, 1), 18, 60);
      region.urbanShare = SimContext.clamp(region.urbanShare + ctx.rng.range(-1, 1), 20, 95);
      for (final ward in region.wards) {
        ward.population = (ward.population * (0.99 + ctx.rng.nextDouble() * 0.02)).round();
        ward.medianAge = SimContext.clamp(ward.medianAge + ctx.rng.range(0, 1), 18, 60);
        if (ctx.rng.chance(0.06)) {
          final parties = ctx.parties.parties;
          if (parties.isEmpty) continue;
          final winner = ctx.rng.pick(parties);
          if (winner.id == ward.ownerPartyId) continue;
          _flip(
            ctx,
            ward,
            winner.id,
            'Demographic drift and a strong local candidate.',
          );
        }
      }
    }
  }

  void _flip(SimContext ctx, MapWard ward, String toPartyId, String reason) {
    if (ward.ownerPartyId == toPartyId) return;
    final from = ward.ownerPartyId;
    ward.ownerPartyId = toPartyId;
    ward.history.add(MapFlip(
      year: ctx.year,
      week: ctx.week,
      fromPartyId: from,
      toPartyId: toPartyId,
      reason: reason,
    ));
    if (ward.history.length > 20) ward.history.removeAt(0);
    ctx.emit(EventTypes.mapChanged, data: {
      'wardId': ward.id,
      'name': ward.name,
      'from': from,
      'to': toPartyId,
      'reason': reason,
    }, because: reason);
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final map = ctx.state.map;
    if (map.regions.isEmpty) _build(ctx);
    switch (event.type) {
      case EventTypes.campaignFinished:
        for (final result in ctx.campaign.lastWards) {
          final ward = map.wardById(result.wardId);
          if (ward == null) continue;
          ward.turnout = result.turnout.round();
          ward.margin = (result.share - 45).abs().round().clamp(1, 40);
          _flip(ctx, ward, result.winnerPartyId, result.reason);
        }
      case EventTypes.electionHeld:
        final seats = event.data['seatsByParty'];
        if (seats is! Map) break;
        for (final ward in map.wards) {
          final partyId = seats.keys.firstWhere(
            (k) => seats[k] is num && (seats[k] as num) > 0,
            orElse: () => ward.ownerPartyId,
          );
          if (ctx.rng.chance(0.25)) {
            _flip(ctx, ward, partyId.toString(), 'The national swing reached this ward.');
          }
        }
      case EventTypes.byElectionCalled:
        final ward = ctx.rng.pickOrNull(map.wards);
        if (ward == null) break;
        final parties = ctx.parties.parties;
        if (parties.isEmpty) break;
        final winner = ctx.rng.pick(parties);
        _flip(ctx, ward, winner.id, 'A by-election after ${event.str('reason')}.');
      default:
        break;
    }
  }
}
