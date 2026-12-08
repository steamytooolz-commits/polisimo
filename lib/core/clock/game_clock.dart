/// In-game calendar. One tick is one week; 52 weeks make a year.
class GameClock {
  static const int weeksPerYear = 52;
  static const int electionCycle = 4;

  int year;
  int week;

  GameClock({this.year = 1998, this.week = 1});

  int get absoluteWeek => (year - 1) * weeksPerYear + week;

  void advance() {
    week++;
    if (week > weeksPerYear) {
      week = 1;
      year++;
    }
  }

  bool get isElectionYear => year % electionCycle == 0;

  /// Campaign season: the run-up to a general election.
  bool get isCampaignSeason => isElectionYear && week >= 33 && week <= 45;

  bool get isBudgetSeason => week >= 10 && week <= 16;

  String get label => 'Week $week, $year';

  String get shortLabel => 'W$week/$year';

  String seasonName([int age = 0]) {
    if (isCampaignSeason) return 'Campaign season';
    if (isBudgetSeason) return 'Budget season';
    if (week <= 13) return 'Spring session';
    if (week <= 26) return 'Summer recess';
    if (week <= 39) return 'Autumn session';
    return 'Winter session';
  }

  int ageOf(int birthYear) => year - birthYear;

  int weeksUntilElection() {
    var y = year;
    var count = 0;
    while (y % electionCycle != 0 && count < 500) {
      y++;
      count += weeksPerYear;
    }
    final weeksThisYear = isElectionYear ? 40 - week : 0;
    return count + (isElectionYear ? weeksThisYear : 0);
  }

  Map<String, Object?> toJson() => {'year': year, 'week': week};

  static GameClock fromJson(Map<String, Object?> json) => GameClock(
        year: (json['year'] as num?)?.toInt() ?? 1998,
        week: (json['week'] as num?)?.toInt() ?? 1,
      );

  @override
  String toString() => label;
}
