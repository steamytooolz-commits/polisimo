import '../../core/bus/sim_event.dart';
import '../../core/module.dart';

/// Owns the passage of time signals. Everything else reacts to these.
class CalendarModule extends SimModule {
  @override
  String get id => 'calendar';

  @override
  int get order => 5;

  @override
  void onTick(SimContext ctx) {
    final clock = ctx.state.clock;
    ctx.emit(EventTypes.weekAdvanced, data: {'year': clock.year, 'week': clock.week});

    if (clock.week == CalendarPhases.campaignStart && clock.isElectionYear) {
      ctx.emit(EventTypes.campaignStarted, data: {'year': clock.year});
      ctx.note('The campaign is on. Every promise is now a headline.');
    }
    if (clock.week == CalendarPhases.electionWeek && clock.isElectionYear) {
      ctx.emit(EventTypes.electionCalled, data: {'year': clock.year});
    }
    if (clock.week == 52) {
      ctx.emit(EventTypes.yearEnded, data: {'year': clock.year});
      ctx.note('${clock.year} is over.');
    }
  }
}

class CalendarPhases {
  static const int campaignStart = 33;
  static const int electionWeek = 41;
  static const int budgetWeek = 12;
}
