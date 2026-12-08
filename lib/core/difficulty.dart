/// Difficulty presets and the meta switches that change how a run plays.
enum Difficulty { easy, normal, hard, brutal }

extension DifficultyRules on Difficulty {
  String get label => switch (this) {
        Difficulty.easy => 'Insider',
        Difficulty.normal => 'Backbencher',
        Difficulty.hard => 'Outsider',
        Difficulty.brutal => 'Fishfood',
      };

  String get description => switch (this) {
        Difficulty.easy => 'Friendly money, forgiving press, faction leaders like you.',
        Difficulty.normal => 'The intended ride. Wins are earned, scandals hurt.',
        Difficulty.hard => 'Thin majorities, hungry journalists, rivals with knives.',
        Difficulty.brutal => 'Every favour costs double and the party wants you gone.',
      };

  double get cashMultiplier => switch (this) {
        Difficulty.easy => 1.5,
        Difficulty.normal => 1.0,
        Difficulty.hard => 0.75,
        Difficulty.brutal => 0.5,
      };

  double get scandalMultiplier => switch (this) {
        Difficulty.easy => 0.7,
        Difficulty.normal => 1.0,
        Difficulty.hard => 1.35,
        Difficulty.brutal => 1.75,
      };

  double get electionBonus => switch (this) {
        Difficulty.easy => 4.0,
        Difficulty.normal => 0.0,
        Difficulty.hard => -3.0,
        Difficulty.brutal => -7.0,
      };

  double get rivalAggression => switch (this) {
        Difficulty.easy => 0.7,
        Difficulty.normal => 1.0,
        Difficulty.hard => 1.3,
        Difficulty.brutal => 1.6,
      };

  int get startingCash => switch (this) {
        Difficulty.easy => 9000,
        Difficulty.normal => 6000,
        Difficulty.hard => 3500,
        Difficulty.brutal => 2000,
      };
}

Difficulty difficultyFromName(String name) => Difficulty.values.firstWhere(
      (d) => d.name == name,
      orElse: () => Difficulty.normal,
    );
