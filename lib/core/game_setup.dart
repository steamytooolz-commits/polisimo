import 'bus/event_bus.dart';
import 'module.dart';
import 'simulation.dart';
import 'state/game_state.dart';
import '../modules/calendar/calendar_module.dart';
import '../modules/campaign/campaign_module.dart';
import '../modules/cast/cast_module.dart';
import '../modules/city/city_module.dart';
import '../modules/conditions/conditions_module.dart';
import '../modules/crime/crime_module.dart';
import '../modules/dynasty/dynasty_module.dart';
import '../modules/plots/plot_module.dart';
import '../modules/syndicate/syndicate_module.dart';
import '../modules/corruption/corruption_module.dart';
import '../modules/diplomacy/diplomacy_module.dart';
import '../modules/economy/economy_module.dart';
import '../modules/elections/election_module.dart';
import '../modules/intelligence/intelligence_module.dart';
import '../modules/legacy/legacy_module.dart';
import '../modules/legislature/legislature_module.dart';
import '../modules/life/life_module.dart';
import '../modules/lifestyle/lifestyle_module.dart';
import '../modules/map/map_module.dart';
import '../modules/media/media_module.dart';
import '../modules/negotiation/negotiation_module.dart';
import '../modules/offices/office_module.dart';
import '../modules/parties/party_module.dart';
import '../modules/people/people_module.dart';
import '../modules/patronage/patronage_module.dart';
import '../modules/persona/persona_module.dart';
import '../modules/press/press_module.dart';
import '../modules/relationships/relationship_module.dart';
import '../modules/security/security_module.dart';
import '../modules/story/story_module.dart';

/// The one place modules are registered. Order is the tick order.
class GameSetup {
  static List<SimModule> modules() => [
        CalendarModule(),
        PersonaModule(),
        LifeModule(),
        LifestyleModule(),
        CastModule(),
        RelationshipModule(),
        PeopleModule(),
        CityModule(),
        ConditionsModule(),
        CrimeModule(),
        PlotModule(),
        SyndicateModule(),
        PartiesModule(),
        OfficeModule(),
        ElectionsModule(),
        CampaignModule(),
        LegislatureModule(),
        MapModule(),
        EconomyModule(),
        MediaModule(),
        StoryModule(),
        CorruptionModule(),
        SecurityModule(),
        DiplomacyModule(),
        IntelligenceModule(),
        PatronageModule(),
        NegotiationModule(),
        PressModule(),
        DynastyModule(),
        LegacyModule(),
      ];

  static Simulation create(GameState state, {EventBus? bus}) => Simulation(
        bus: bus ?? EventBus(),
        state: state,
        modules: modules(),
      );
}
