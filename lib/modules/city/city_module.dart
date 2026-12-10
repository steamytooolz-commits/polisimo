import '../../core/bus/sim_event.dart';
import '../../core/module.dart';

/// The city changes once a year.
///
/// A district does not flip overnight. Rent climbs while wages do not, a gang
/// grows after a bad policing year, a closed works leaves a street angrier.
/// The module reads the national economy, the security slice and the active
/// conditions, then writes one short, dated change per district.
class CityModule extends SimModule {
  @override
  String get id => 'city';

  @override
  int get order => 24;

  @override
  Set<String> get interests => {
        EventTypes.recessionStarted,
        EventTypes.boomStarted,
        EventTypes.crimeCommitted,
        EventTypes.riotBrokeOut,
        EventTypes.disaster,
      };

  @override
  void onTick(SimContext ctx) {
    final city = ctx.city;
    if (city.districts.isEmpty) return;
    if (ctx.week != 1 || city.lastDriftYear == ctx.year) return;
    city.lastDriftYear = ctx.year;
    var changed = 0;

    for (final district in city.districts) {
      final beforeMood = district.mood;
      final beforeCrime = district.crimeRate;

      final rentPush = (ctx.economy.inflation * 0.8).round();
      district.rentIndex = (district.rentIndex + rentPush).clamp(40, 320);
      district.unemployment = (ctx.economy.unemployment.round() +
              (district.wealth < 35 ? 4 : -1) +
              ctx.rng.range(-1, 2))
          .clamp(1, 35);

      final policing = district.policePresence;
      final hardship = 100 - district.wealth;
      district.crimeRate = (district.crimeRate +
              (hardship ~/ 22) +
              (district.unemployment > 12 ? 2 : 0) -
              (policing ~/ 28) +
              ctx.rng.range(-3, 3))
          .clamp(5, 95);
      district.gangStrength = (district.gangStrength +
              (district.crimeRate > 55 ? 2 : -1) +
              ctx.rng.range(-2, 2))
          .clamp(0, 95);

      var moodPush = 0;
      if (ctx.economy.inRecession) moodPush -= 3;
      if (ctx.economy.boom) moodPush += 2;
      if (ctx.conditions.has('strike')) moodPush -= 2;
      if (ctx.conditions.has('crimeWave')) moodPush -= 2;
      if (ctx.conditions.has('flood') && district.id == 'docks') moodPush -= 4;
      if (ctx.conditions.has('blackout') && district.id == 'outer_estates') moodPush -= 3;
      moodPush += (district.rentIndex > 140 ? -1 : 0);
      moodPush += ctx.rng.range(-2, 2);
      district.mood = (district.mood + moodPush).clamp(0, 100);

      if (district.mood != beforeMood || district.crimeRate != beforeCrime) {
        changed++;
        final reason = district.crimeRate >= beforeCrime + 4
            ? 'crime rose'
            : district.rentIndex > 130
                ? 'rent rose again'
                : ctx.economy.inRecession
                    ? 'the recession reached the high street'
                    : 'the year turned';
        district.addChange(ctx.year, '$reason. Mood ${district.mood}, crime ${district.crimeRate}.');
      }
    }

    if (changed > 0) {
      ctx.emit(EventTypes.cityChanged, data: {
        'year': ctx.year,
        'districts': changed,
        'mood': city.averageMood,
      });
      ctx.note('${city.name} changed in ${ctx.year}. $changed districts moved.',
          cause: 'rent, work and policing');
    }
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final city = ctx.city;
    if (city.districts.isEmpty) return;
    switch (event.type) {
      case EventTypes.riotBrokeOut:
        final d = city.mostDangerous;
        if (d == null) return;
        d.mood = (d.mood - 8).clamp(0, 100);
        d.crimeRate = (d.crimeRate + 5).clamp(0, 100);
        d.addChange(ctx.year, 'A riot on the high street. Shops shut for a week.');
      case EventTypes.disaster:
        final d = city.byId(event.str('districtId'));
        if (d == null) return;
        d.mood = (d.mood - 10).clamp(0, 100);
        d.addChange(ctx.year, 'The flood water reached the ground floors.');
      case EventTypes.crimeCommitted:
        final d = city.byId(event.str('districtId'));
        if (d == null) return;
        d.crimeRate = (d.crimeRate + 1).clamp(0, 100);
      default:
        break;
    }
  }
}
