import 'bus/event_bus.dart';
import 'bus/sim_event.dart';
import 'decision_card.dart';
import 'rng/sim_rng.dart';
import 'state/game_state.dart';
import '../modules/corruption/corruption_state.dart';
import '../modules/diplomacy/diplomacy_state.dart';
import '../modules/economy/economy_state.dart';
import '../modules/elections/election_state.dart';
import '../modules/intelligence/intelligence_state.dart';
import '../modules/legacy/legacy_state.dart';
import '../modules/legislature/legislature_state.dart';
import '../modules/life/life_state.dart';
import '../modules/map/map_state.dart';
import '../modules/media/media_state.dart';
import '../modules/campaign/campaign_state.dart';
import '../modules/cast/cast_state.dart';
import '../modules/city/city_state.dart';
import '../modules/conditions/conditions_state.dart';
import '../modules/crime/crime_state.dart';
import '../modules/dynasty/dynasty_state.dart';
import '../modules/plots/plot_state.dart';
import '../modules/syndicate/syndicate_state.dart';
import '../modules/offices/office_state.dart';
import '../modules/parties/party_state.dart';
import '../modules/people/people_state.dart';
import '../modules/press/press_state.dart';
import '../modules/patronage/patronage_state.dart';
import '../modules/persona/persona_state.dart';
import '../modules/relationships/relationship_state.dart';
import '../modules/security/security_state.dart';

/// Smallest possible module contract.
///
/// A module reads the shared state, mutates only its own slice, publishes
/// events and reacts to events it declared interest in. It never imports or
/// calls another module's logic.
abstract class SimModule {
  String get id;

  /// Lower runs earlier within a week. The calendar runs first, legacy last.
  int get order => 50;

  /// Event names this module wants delivered to [onEvent].
  Set<String> get interests => const <String>{};

  void onTick(SimContext ctx);

  void onEvent(SimContext ctx, SimEvent event) {}

  /// Handles a direct player action (a button in the UI rather than a weekly
  /// card). Return true when the action was yours to handle.
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) => false;
}

/// Everything a module may touch during one tick.
///
/// Events emitted here are queued in [outbox] and published by the engine after
/// the module returns, which keeps ticks deterministic and avoids re-entrant
/// half-updated state.
class SimContext {
  final GameState state;
  final SimRng rng;
  final EventBus bus;
  final String moduleId;
  final List<SimEvent> outbox = <SimEvent>[];

  SimContext({
    required this.state,
    required this.rng,
    required this.bus,
    required this.moduleId,
  });

  int get tick => state.tick;
  int get year => state.clock.year;
  int get week => state.clock.week;

  PersonaState get persona => state.persona;
  RelationshipState get relationships => state.relationships;
  PartyState get parties => state.parties;
  ElectionState get elections => state.elections;
  LegislatureState get legislature => state.legislature;
  EconomyState get economy => state.economy;
  MediaState get media => state.media;
  CorruptionState get corruption => state.corruption;
  SecurityState get security => state.security;
  DiplomacyState get diplomacy => state.diplomacy;
  IntelligenceState get intelligence => state.intelligence;
  PatronageState get patronage => state.patronage;
  LegacyState get legacy => state.legacy;
  PeopleState get people => state.people;
  CampaignState get campaign => state.campaign;
  OfficeState get office => state.office;
  PressState get press => state.press;
  MapState get map => state.map;
  LifeState get life => state.life;
  CastState get cast => state.cast;
  CityState get city => state.city;
  ConditionsState get conditions => state.conditions;
  CrimeState get crime => state.crime;
  PlotState get plots => state.plots;
  DynastyState get dynasty => state.dynasty;
  SyndicateState get syndicate => state.syndicate;

  void emit(String type, {Map<String, Object?> data = const {}, String? because}) {
    outbox.add(SimEvent(type, tick: tick, data: data, because: because));
  }

  void note(String text, {String? cause}) {
    state.log(moduleId, text, cause: cause);
  }

  void offerCard(DecisionCard card) {
    final exists = state.pendingCards.any((c) => c.id == card.id);
    if (!exists) state.pendingCards.add(card);
  }

  String newId(String prefix) => '${prefix}_${tick}_${rng.range(1000, 99999)}';

  /// Convenience for modules that want to award an achievement idempotently.
  void unlock(String achievementId, String label) {
    if (state.legacy.achievements.contains(achievementId)) return;
    state.legacy.achievements.add(achievementId);
    emit(EventTypes.achievementUnlocked, data: {'id': achievementId, 'label': label});
    note('Achievement unlocked: $label');
  }

  static int clamp(int value, int min, int max) => value < min ? min : (value > max ? max : value);
}
