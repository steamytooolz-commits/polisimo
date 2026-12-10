/// One thing the player can start without waiting for a card.
class ActivityDef {
  final String id;
  final String name;
  final String track;
  final String description;
  final int cost;
  final int minAge;
  final String costNote;

  const ActivityDef({
    required this.id,
    required this.name,
    required this.track,
    required this.description,
    this.cost = 0,
    this.minAge = 16,
    this.costNote = 'An evening',
  });
}

const List<ActivityDef> activities = [
  ActivityDef(
    id: 'train_baths',
    name: 'Train at the Varden baths',
    track: 'fitness',
    description: 'The pool on Pellham Street opens at six. The water is cold and the regulars '
        'do not talk.',
    cost: 200,
    costNote: '\$200 and a month of mornings',
  ),
  ActivityDef(
    id: 'run_docks',
    name: 'Run the docks loop',
    track: 'fitness',
    description: 'Four miles past the cranes before the shift changes. Free, and it hurts.',
    costNote: 'A month of evenings',
  ),
  ActivityDef(
    id: 'speaking_class',
    name: 'Public speaking class',
    track: 'charm',
    description: 'A room above the library, twelve people and a tutor who makes you stand up.',
    cost: 600,
    costNote: '\$600 and eight weeks',
  ),
  ActivityDef(
    id: 'host_dinner',
    name: 'Host a dinner',
    track: 'charm',
    description: 'Six people, one table, and a guest list that is a political act.',
    cost: 400,
    costNote: '\$400 and an evening',
  ),
  ActivityDef(
    id: 'read_briefings',
    name: 'Read the briefing books',
    track: 'intellect',
    description: 'The council reports nobody opens, and the budget annex nobody quotes.',
    costNote: 'A month of evenings',
  ),
  ActivityDef(
    id: 'evening_college',
    name: 'Evening course at Varden College',
    track: 'intellect',
    description: 'Economics on Tuesdays, taught by a man who has never worked outside a university.',
    cost: 1200,
    minAge: 18,
    costNote: '\$1,200 and a term',
  ),
  ActivityDef(
    id: 'fix_furniture',
    name: 'Fix and sell furniture',
    track: 'craft',
    description: 'A bench in the yard, a van on Sundays and a market stall that will take a risk.',
    cost: 300,
    costNote: '\$300 for tools and a stall',
  ),
  ActivityDef(
    id: 'small_business',
    name: 'Start a small business',
    track: 'craft',
    description: 'A lock-up in Mill Quarter and a name over the door. The rates are due in April.',
    cost: 3000,
    minAge: 20,
    costNote: '\$3,000 and a year of Saturdays',
  ),
  ActivityDef(
    id: 'walk_wards',
    name: 'Walk the wards',
    track: 'street',
    description: 'Doors, stairwells and the people who know which street is safe after dark.',
    costNote: 'A month of evenings',
  ),
  ActivityDef(
    id: 'small_scheme',
    name: 'Run a small scheme',
    track: 'street',
    description: 'A van, a buyer and a story that holds for one night.',
    cost: 500,
    costNote: '\$500 and a risk',
  ),
  ActivityDef(
    id: 'parish_volunteer',
    name: 'Volunteer at the parish',
    track: 'faith',
    description: 'The food bank on Ash Row needs hands on Thursday and someone to listen.',
    costNote: 'A month of Thursdays',
  ),
  ActivityDef(
    id: 'sit_with_dying',
    name: 'Sit with the dying',
    track: 'faith',
    description: 'The hospice in Old Town has a list of people with no one left to visit.',
    costNote: 'A hard winter',
  ),
  ActivityDef(
    id: 'campaign_local',
    name: 'Campaign locally',
    track: 'charm',
    description: 'A street stall, a clipboard and a conversation with a man who has voted the same '
        'way since 1974.',
    cost: 200,
    minAge: 18,
    costNote: '\$200 and a month of Saturdays',
  ),
];

ActivityDef? activityById(String id) {
  for (final a in activities) {
    if (a.id == id) return a;
  }
  return null;
}
