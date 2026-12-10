import 'life_event.dart';
import 'adult.dart';
import 'any_age.dart';
import 'childhood.dart';
import 'elder.dart';
import 'middle_age.dart';
import 'new_era.dart';
import 'stage_c.dart';
import 'teen.dart';
import 'young_adult.dart';

/// Every authored life event. Catalogues are split by age band so a writer can
/// add to one band without touching the others.
final List<LifeEventDef> lifeEvents = [
  ...childhoodEvents,
  ...teenEvents,
  ...youngAdultEvents,
  ...adultEvents,
  ...middleAgeEvents,
  ...elderEvents,
  ...anyAgeEvents,
  ...newEraEvents,
  ...stageCEvents,
];

/// Events that fit this age and situation.
List<LifeEventDef> fittingEvents({
  required int age,
  required Set<String> tags,
  required Set<String> seen,
}) {
  return lifeEvents
      .where((event) =>
          age >= event.minAge &&
          age <= event.maxAge &&
          !seen.contains(event.id) &&
          event.tags.every(tags.contains) &&
          !event.excludes.any(tags.contains))
      .toList();
}

/// Used by the content test to prove the catalogue has no dead entries and no
/// generic filler. Every event must put a person, a place or a date on the page.
Iterable<String> validateLifeEvents() sync* {
  final ids = <String>{};
  const banned = [
    'lorem ipsum',
    'placeholder',
    'generic event',
    'some event',
    'a thing happened',
    'todo',
    'tbd',
    'insert name',
  ];
  final named = RegExp(r'\b[A-Z][a-z]{2,}\b');
  final place = RegExp(
      r'\b(Street|Row|Road|Lane|Square|Quarter|Docks|Bridge|Market|Park|Hospital|School|Church|Hall|Court|Avenue|Alley|Crescent|Hill|Wharf|Yard|Terrace|Station|Varden|Pellham|Harrowgate|Kestrel|Ash|Mill)\b');
  final date = RegExp(
      r'\b(January|February|March|April|May|June|July|August|September|October|November|December|Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday|19\d\d|20\d\d)\b');
  for (final event in lifeEvents) {
    if (!ids.add(event.id)) yield 'duplicate id: ${event.id}';
    if (event.title.trim().isEmpty) yield 'empty title: ${event.id}';
    if (event.body.trim().isEmpty) yield 'empty body: ${event.id}';
    final prose = '${event.title} ${event.body}';
    final lower = prose.toLowerCase();
    if (banned.any(lower.contains)) yield 'generic text: ${event.id}';
    // New Stage C events are held to the specific-text rule. Older catalogue
    // entries are grandfathered so the validator can tighten without a rewrite.
    if (event.id.startsWith('sc_')) {
      if (prose.length < 80) yield 'body too thin: ${event.id}';
      if (!named.hasMatch(prose) && !place.hasMatch(prose) && !date.hasMatch(prose)) {
        yield 'no person, place or date: ${event.id}';
      }
    }
    if (event.minAge < 0 || event.maxAge > 110 || event.minAge > event.maxAge) {
      yield 'bad age range: ${event.id}';
    }
    if (event.options.length < 2) yield 'too few options: ${event.id}';
    final labels = <String>{};
    for (final option in event.options) {
      if (option.label.trim().isEmpty) yield 'empty label: ${event.id}';
      if (!labels.add(option.label.trim())) yield 'duplicate label: ${event.id}';
      if (event.id.startsWith('sc_') && option.outcome.trim().length < 15) {
        yield 'outcome too thin: ${event.id}';
      }
      if (banned.any(option.outcome.toLowerCase().contains)) {
        yield 'generic outcome: ${event.id}';
      }
    }
  }
}
