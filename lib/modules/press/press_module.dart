import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'memoir.dart';
import 'press_state.dart';

/// The long record.
///
/// Every few weeks a headline about the player is written down and kept. The
/// archive is browsable by year, so a 30 year career can be read as a press
/// history. Scandals that start small build through named stages and then pay
/// off. At the end, the same record produces an obituary and the rival's
/// memoir.
class PressModule extends SimModule {
  @override
  String get id => 'press';

  @override
  int get order => 78;

  @override
  Set<String> get interests => {
        EventTypes.scandalExposed,
        EventTypes.electionWon,
        EventTypes.electionLost,
        EventTypes.campaignFinished,
        EventTypes.billPassed,
        EventTypes.billFailed,
        EventTypes.personPromoted,
        EventTypes.personLeak,
        EventTypes.personDied,
        EventTypes.promotionGained,
        EventTypes.fired,
        EventTypes.gameOver,
        EventTypes.death,
      };

  @override
  void onTick(SimContext ctx) {
    final press = ctx.press;
    if (ctx.week % 3 == 1) _writeHeadline(ctx);
    _tickArc(ctx);

    if (ctx.state.isOver && press.obituary == null) {
      _finish(ctx);
    }
  }

  void _writeHeadline(SimContext ctx) {
    final press = ctx.press;
    final persona = ctx.persona;
    final office = persona.office.title.toLowerCase();
    final tone = (persona.approval - 45) + (ctx.media.pressRelations - 45) ~/ 2;
    final outlet = ctx.media.outlets.isEmpty
        ? 'The Wire'
        : ctx.rng.pick(ctx.media.outlets).name;
    final tag = ctx.media.scandalPressure > 15
        ? 'scandal'
        : (ctx.persona.office.rank >= 2 ? 'career' : 'life');
    final subject = ctx.persona.name;
    final party = ctx.parties.playerParty?.abbrev ?? 'independent';

    final bank = <String, List<String>>{
      'career': [
        if (persona.approval >= 55) '$subject: the $office who makes it look easy',
        if (persona.approval >= 55) 'Poll surge puts $subject at the centre of the $party story',
        if (persona.approval < 40) 'Questions for $subject after a difficult week in the $office',
        if (persona.approval < 40) "'Out of ideas': critics turn on $subject",
        '$subject returns to the dispatch box, and the chamber goes quiet',
        'The quiet reinvention of $subject',
      ],
      'scandal': [
        'Papers ask what $subject knew, and when',
        'A second source, a third denial: the $subject file grows',
        ctx.press.openArc == null
            ? 'Standards committee writes to $subject'
            : '${ctx.press.openArc!.stageLabel}: $subject under pressure',
        'The story that will not go away',
      ],
      'life': [
        if (persona.health < 60) '$subject takes a week away on doctor\'s orders',
        '$subject: "politics is a way of life, not a job"',
        'A brief profile of $subject, ${persona.background.toLowerCase()} turned $office',
        'The human cost of the long hours',
      ],
    };
    final choices = bank[tag] ?? bank['career']!;
    final headline = ctx.rng.pick(choices);
    final item = PressItem(
      year: ctx.year,
      week: ctx.week,
      outlet: outlet,
      headline: headline,
      tag: tag,
      tone: tone.clamp(-100, 100),
    );
    press.archive.add(item);
    press.lastHeadlineTick = ctx.tick;
    if (press.archive.length >= 25) ctx.unlock('byline', 'Collected 25 headlines');
    if (press.archive.length > 240) press.archive.removeAt(0);
    ctx.media.lastHeadline = headline;
    ctx.media.headlineTick = ctx.tick;
  }

  void _tickArc(SimContext ctx) {
    final press = ctx.press;
    final arc = press.arc;
    if (arc == null || arc.resolved) {
      if (ctx.media.scandalPressure >= 12 && ctx.state.media.openScandals.isNotEmpty) {
        final scandal = ctx.state.media.openScandals.first;
        press.arc = ScandalArc(
          title: scandal.title,
          severity: scandal.severity,
          stage: 1,
          weeksOpen: 0,
        );
        _publish(ctx, 'Questions for ${ctx.persona.name} over ${scandal.title.toLowerCase()}', -25);
      }
      return;
    }
    arc.weeksOpen += 1;
    if (arc.weeksOpen % 2 == 0 && arc.stage < 4) {
      arc.stage += 1;
      final tone = -20 - arc.stage * 10;
      _publish(ctx, _stageHeadline(ctx, arc), tone);
      ctx.emit(EventTypes.scandalEscalated, data: {
        'title': arc.title,
        'stage': arc.stage,
      });
    }
    if (arc.weeksOpen >= 8 || arc.stage >= 4) {
      _payoff(ctx, arc);
    }
  }

  String _stageHeadline(SimContext ctx, ScandalArc arc) {
    final name = ctx.persona.name;
    return switch (arc.stage) {
      1 => 'Questions for $name over ${arc.title.toLowerCase()}',
      2 => 'Allegations published in the ${arc.title.toLowerCase()} affair',
      3 => '$name called before the standards committee',
      _ => 'The verdict week: $name waits',
    };
  }

  void _publish(SimContext ctx, String headline, int tone) {
    final outlet = ctx.media.outlets.length > 1
        ? ctx.media.outlets[1].name
        : 'The National Herald';
    ctx.press.archive.add(PressItem(
      year: ctx.year,
      week: ctx.week,
      outlet: outlet,
      headline: headline,
      tag: 'scandal',
      tone: tone,
    ));
    if (ctx.press.archive.length > 180) {
      ctx.press.archive.removeRange(0, ctx.press.archive.length - 180);
    }
    ctx.media.lastHeadline = headline;
    ctx.media.headlineTick = ctx.tick;
  }

  void _payoff(SimContext ctx, ScandalArc arc) {
    final persona = ctx.persona;
    final survival = persona.integrity * 0.5 +
        persona.influence * 0.2 +
        ctx.media.pressRelations * 0.2 -
        arc.severity * 0.3;
    arc.resolved = true;
    ctx.press.arcsCompleted += 1;
    if (survival > 45) {
      arc.payoff = 'Cleared. The committee found no case to answer, and the story collapsed.';
      persona.approval = SimContext.clamp(persona.approval + 6, 0, 100);
      ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat - 15, 0, 100);
      ctx.emit(EventTypes.scandalSurvived, data: {'title': arc.title});
      ctx.note('You survived the ${arc.title.toLowerCase()} affair.', cause: 'no case to answer');
    } else {
      arc.payoff = 'Damaged. The story cost you the benefit of the doubt.';
      persona.approval = SimContext.clamp(persona.approval - 10, 0, 100);
      persona.fame = SimContext.clamp(persona.fame - 4, 0, 100);
      ctx.legacy.score -= 3;
      ctx.emit(EventTypes.scandalDamaged, data: {'title': arc.title});
      ctx.note('The ${arc.title.toLowerCase()} affair left a mark on the record.',
          cause: 'the story ran for weeks');
    }
    _publish(ctx, arc.payoff!, survival > 45 ? 20 : -30);
    arc.title = arc.title;
  }

  void _finish(SimContext ctx) {
    final press = ctx.press;
    ctx.unlock('memoir', 'A career that earned a memoir');
    press.obituary = obituaryFrom(ctx.state);
    final memoir = rivalMemoirFrom(ctx.state);
    press
      ..memoirTitle = memoir.title
      ..memoirAuthor = memoir.author
      ..memoir = memoir.chapters;
    ctx.note('The record is closed. The archive holds ${press.archive.length} headlines.');
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    switch (event.type) {
      case EventTypes.scandalExposed:
        _publish(ctx, 'Scandal: ${event.str('title')}', -20 - event.n('severity').toInt());
      case EventTypes.billPassed:
        _publish(ctx, '${event.str('title')} passes after a long night', 5);
      case EventTypes.billFailed:
        _publish(ctx, '${event.str('title')} defeated in the house', -8);
      case EventTypes.electionWon:
        _publish(ctx, '${ctx.persona.name} wins: "the work starts tomorrow"', 20);
      case EventTypes.electionLost:
        _publish(ctx, 'Defeat for ${ctx.persona.name} as the count turns', -25);
      case EventTypes.campaignFinished:
        final won = event.flag('won');
        _publish(
          ctx,
          won
              ? 'Ward by ward, ${ctx.persona.name} takes it'
              : 'The map turns against ${ctx.persona.name}',
          won ? 18 : -18,
        );
      case EventTypes.personPromoted:
        _publish(ctx, '${event.str('name')} rises to ${event.str('career').toLowerCase()}', 0);
      case EventTypes.personLeak:
        _publish(ctx, 'Leak traced to ${event.str('name')}', -10);
      case EventTypes.personDied:
        _publish(ctx, 'Obituary: ${event.str('name')}, ${event.n('age').toInt()}', 0);
      case EventTypes.promotionGained:
        _publish(ctx, '${ctx.persona.name} appointed ${event.str('to')}', 12);
      case EventTypes.fired:
        _publish(ctx, '${ctx.persona.name} loses the post', -15);
      case EventTypes.death:
      case EventTypes.gameOver:
        _finish(ctx);
      default:
        break;
    }
  }
}
