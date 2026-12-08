import 'bus/event_bus.dart';
import 'module.dart';
import 'simulation.dart';
import 'state/game_state.dart';
import '../modules/calendar/calendar_module.dart';
import '../modules/corruption/corruption_module.dart';
import '../modules/diplomacy/diplomacy_module.dart';
import '../modules/economy/economy_module.dart';
import '../modules/elections/election_module.dart';
import '../modules/intelligence/intelligence_module.dart';
import '../modules/legacy/legacy_module.dart';
import '../modules/legislature/legislature_module.dart';
import '../modules/media/media_module.dart';
import '../modules/negotiation/negotiation_module.dart';
import '../modules/parties/party_module.dart';
import '../modules/patronage/patronage_module.dart';
import '../modules/persona/persona_module.dart';
import '../modules/relationships/relationship_module.dart';
import '../modules/security/security_module.dart';

/// The one place modules are registered. Order is the tick order.
class GameSetup {
  static List<SimModule> modules() => [
        CalendarModule(),
        PersonaModule(),
        RelationshipModule(),
        PartiesModule(),
        ElectionsModule(),
        LegislatureModule(),
        EconomyModule(),
        MediaModule(),
        CorruptionModule(),
        SecurityModule(),
        DiplomacyModule(),
        IntelligenceModule(),
        PatronageModule(),
        NegotiationModule(),
        LegacyModule(),
      ];

  static Simulation create(GameState state, {EventBus? bus}) => Simulation(
        bus: bus ?? EventBus(),
        state: state,
        modules: modules(),
      );
}
