import '../modules/parties/party_state.dart';

/// Backgrounds the player can pick at character creation. Each changes starting
/// stats, cash and the trait list, which other modules read.
class BackgroundOption {
  final String id;
  final String name;
  final String blurb;
  final Map<String, int> stats;
  final int cashBonus;
  final int influenceBonus;
  final List<String> traits;

  const BackgroundOption({
    required this.id,
    required this.name,
    required this.blurb,
    required this.stats,
    this.cashBonus = 0,
    this.influenceBonus = 0,
    this.traits = const [],
  });
}

const List<BackgroundOption> backgrounds = [
  BackgroundOption(
    id: 'activist',
    name: 'Street activist',
    blurb: 'You learned to speak before you learned to file. Rallies are your natural habitat.',
    stats: {'charisma': 12, 'intellect': 2, 'integrity': 6, 'ruthlessness': -4},
    influenceBonus: 2,
    traits: ['Crowd reader'],
  ),
  BackgroundOption(
    id: 'staffer',
    name: 'Party staffer',
    blurb: 'Ten years of photocopying manifestos and knowing where every body is buried.',
    stats: {'intellect': 8, 'charisma': 4, 'integrity': -3, 'ruthlessness': 8},
    influenceBonus: 5,
    traits: ['Machine insider'],
  ),
  BackgroundOption(
    id: 'union',
    name: 'Union organiser',
    blurb: 'You have negotiated with men who own buildings. You are not impressed by buildings.',
    stats: {'charisma': 6, 'intellect': 4, 'integrity': 5, 'ruthlessness': 4},
    influenceBonus: 3,
    cashBonus: 4000,
    traits: ['Shop floor'],
  ),
  BackgroundOption(
    id: 'lawyer',
    name: 'Human rights lawyer',
    blurb: 'You won cases nobody thought could be won and made enemies with filing cabinets.',
    stats: {'intellect': 14, 'charisma': 3, 'integrity': 7, 'ruthlessness': -2},
    cashBonus: 12000,
    traits: ['Cross-examiner'],
  ),
  BackgroundOption(
    id: 'business',
    name: 'Family business heir',
    blurb: 'Your father knows the mayor. Your mother knows the mayor\'s wife. Money opens doors.',
    stats: {'charisma': 5, 'intellect': 5, 'integrity': -6, 'ruthlessness': 10},
    cashBonus: 30000,
    traits: ['Old money'],
  ),
  BackgroundOption(
    id: 'journalist',
    name: 'Investigative journalist',
    blurb: 'You know how the press kills a career, because you used to do it.',
    stats: {'intellect': 10, 'charisma': 7, 'integrity': 5, 'ruthlessness': 3},
    influenceBonus: 1,
    traits: ['Knows the editors'],
  ),
  BackgroundOption(
    id: 'officer',
    name: 'Reserve officer',
    blurb: 'Discipline, a medal and a network of people who call you "sir".',
    stats: {'charisma': 6, 'intellect': 6, 'integrity': 3, 'ruthlessness': 8},
    traits: ['Command presence'],
  ),
  BackgroundOption(
    id: 'academic',
    name: 'University lecturer',
    blurb: 'You wrote the paper the party now pretends it commissioned.',
    stats: {'intellect': 16, 'charisma': 1, 'integrity': 6, 'ruthlessness': -3},
    traits: ['Policy brain'],
  ),
];

class RegionOption {
  final String id;
  final String name;
  final String blurb;
  final int localSupport;
  final int turnout;
  final bool urban;

  const RegionOption({
    required this.id,
    required this.name,
    required this.blurb,
    required this.localSupport,
    required this.turnout,
    this.urban = true,
  });
}

const List<RegionOption> regions = [
  RegionOption(
    id: 'capital',
    name: 'Capital District',
    blurb: 'Ministries, media and the best restaurants. Expensive, watched, useful.',
    localSupport: 4,
    turnout: 62,
  ),
  RegionOption(
    id: 'north',
    name: 'Northern Belt',
    blurb: 'Old industry, new precarity. Loyal to whoever shows up.',
    localSupport: 2,
    turnout: 52,
  ),
  RegionOption(
    id: 'coast',
    name: 'Coastal Cities',
    blurb: 'Trade money, coffee shops, and an allergy to anything that looks like ideology.',
    localSupport: 0,
    turnout: 58,
  ),
  RegionOption(
    id: 'heartland',
    name: 'Rural Heartland',
    blurb: 'Three newspapers, one radio station, long memories.',
    localSupport: -3,
    turnout: 48,
    urban: false,
  ),
  RegionOption(
    id: 'border',
    name: 'Border Province',
    blurb: 'Everything is a border here: trade, languages, grudges.',
    localSupport: -1,
    turnout: 45,
    urban: false,
  ),
];

class IdeologyPreset {
  final String id;
  final String name;
  final String blurb;
  final Ideology ideology;

  const IdeologyPreset(this.id, this.name, this.blurb, this.ideology);
}

const List<IdeologyPreset> ideologyPresets = [
  IdeologyPreset(
    'social_democrat',
    'Social democrat',
    'Public services, unions, managed markets.',
    Ideology(economy: -45, social: -25, authority: 5, environment: 50, nationalism: 20),
  ),
  IdeologyPreset(
    'liberal',
    'Market liberal',
    'Low taxes, open trade, personal freedom.',
    Ideology(economy: 60, social: -20, authority: -40, environment: 25, nationalism: 15),
  ),
  IdeologyPreset(
    'conservative',
    'Traditional conservative',
    'Order, nation, family, slow change.',
    Ideology(economy: 35, social: 45, authority: 35, environment: 20, nationalism: 55),
  ),
  IdeologyPreset(
    'populist',
    'Populist',
    'The elite failed; you are the answer.',
    Ideology(economy: -10, social: 40, authority: 55, environment: 10, nationalism: 85),
  ),
  IdeologyPreset(
    'technocrat',
    'Technocrat',
    'Evidence, delivery, spreadsheets that reconcile.',
    Ideology(economy: 10, social: -5, authority: 15, environment: 45, nationalism: 10),
  ),
  IdeologyPreset(
    'green',
    'Green radical',
    'Ecological limits first, growth as a question.',
    Ideology(economy: -30, social: -55, authority: -25, environment: 90, nationalism: 5),
  ),
];

/// Names used for NPC generation.
const List<String> firstNames = [
  'Ada', 'Branko', 'Cora', 'Dario', 'Elin', 'Felix', 'Greta', 'Hana', 'Ines', 'Jonas',
  'Katja', 'Lior', 'Marek', 'Nina', 'Otto', 'Petra', 'Quinn', 'Rafe', 'Sofia', 'Tove',
  'Ulrich', 'Vera', 'Wiktor', 'Xenia', 'Yara', 'Zolt', 'Amara', 'Boris', 'Clio', 'Dmitri',
];

const List<String> lastNames = [
  'Aksoy', 'Bauer', 'Costa', 'Dumas', 'Eriksen', 'Farkas', 'Gallo', 'Haas', 'Ivanova',
  'Jansen', 'Kovac', 'Laine', 'Moreau', 'Novak', 'Ostrowski', 'Pahl', 'Quente', 'Rosen',
  'Sato', 'Tamm', 'Ulloa', 'Vint', 'Wexler', 'Yorke', 'Zander',
];
