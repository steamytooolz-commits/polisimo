import 'life_event.dart';
import 'adult.dart';
import 'any_age.dart';
import 'childhood.dart';
import 'elder.dart';
import 'middle_age.dart';
import 'new_era.dart';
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

/// Used by the content test to prove the catalogue has no dead entries.
Iterable<String> validateLifeEvents() sync* {
  final ids = <String>{};
  for (final event in lifeEvents) {
    if (!ids.add(event.id)) yield 'duplicate id: ${event.id}';
    if (event.title.trim().isEmpty) yield 'empty title: ${event.id}';
    if (event.body.trim().isEmpty) yield 'empty body: ${event.id}';
    if (event.minAge < 0 || event.maxAge > 110 || event.minAge > event.maxAge) {
      yield 'bad age range: ${event.id}';
    }
    if (event.options.length < 2) yield 'too few options: ${event.id}';
    for (final option in event.options) {
      if (option.label.trim().isEmpty) yield 'empty label: ${event.id}';
      if (option.outcome.trim().isEmpty) yield 'empty outcome: ${event.id}';
    }
  }
}
