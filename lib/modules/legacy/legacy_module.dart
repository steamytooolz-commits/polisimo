import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'legacy_state.dart';

/// The history book. Watches every event, keeps the score, and writes the final
/// obituary when the run ends.
class LegacyModule extends SimModule {
  @override
  String get id => 'legacy';

  @override
  int get order => 90;

  @override
  Set<String> get interests => const {'*'};

  @override
  void onTick(SimContext ctx) {
    final legacy = ctx.legacy;
    final p = ctx.persona;

    legacy.score = _score(ctx);

    if (p.office.rank >= Office.mp.rank) legacy.yearsInOffice++;

    _checkAchievements(ctx);

    if (ctx.week == 1) {
      legacy.historyBook.add(_yearLine(ctx));
      if (legacy.historyBook.length > 40) legacy.historyBook.removeAt(0);
    }

    // Retirement is a stage of life now, not the end of the run. Only death
    // closes the book.
    if (!p.alive && !legacy.gameOver) {
      _closeTheBook(ctx, dead: true);
    }
  }

  int _score(SimContext ctx) {
    final p = ctx.persona;
    var score = ctx.legacy.billsPassed * 4 +
        ctx.legacy.electionsWon * 6 +
        ctx.legacy.yearsInOffice ~/ 2 +
        p.office.rank * 12 +
        p.approval ~/ 2 +
        p.fame ~/ 3 +
        ctx.patronage.jobsHandedOut ~/ 2 +
        ctx.diplomacy.reputation ~/ 5 +
        p.assets ~/ 4000 -
        p.criminalRecord ~/ 2 -
        ctx.corruption.ledgers.length * 3 -
        ctx.media.scandalPressure;

    if (p.office == Office.president) score += 40;
    if (ctx.parties.isLeader) score += 20;
    return score < 0 ? 0 : score;
  }

  void _checkAchievements(SimContext ctx) {
    final p = ctx.persona;
    final legacy = ctx.legacy;

    if (legacy.billsPassed >= 1) ctx.unlock('first_bill', 'Passed your first bill');
    if (p.office.rank >= Office.councillor.rank) {
      ctx.unlock('councillor', 'Won your first elected office');
    }
    if (p.office.rank >= Office.mp.rank) ctx.unlock('mp', 'Entered parliament');
    if (p.office == Office.president) ctx.unlock('president', 'Became head of government');
    if (ctx.parties.isLeader) ctx.unlock('leader', 'Led a party');
    if (p.criminalRecord >= 30) ctx.unlock('criminal', 'A criminal record');
    if (p.inPrison) ctx.unlock('jailbird', 'Served time');
    if (ctx.security.survivedAttempts > 0) {
      ctx.unlock('survivor', 'Survived an assassination attempt');
    }
    if (ctx.corruption.ledgers.length >= 5) {
      ctx.unlock('sugar_daddy', 'Five envelopes, five friends');
    }
    if (ctx.intelligence.blackmailUsed >= 3) {
      ctx.unlock('kingmaker', 'Used intelligence to swing three decisions');
    }
    if (ctx.legacy.electionsFought >= 5) ctx.unlock('veteran', 'Fought five elections');
    if (p.fame >= 85) ctx.unlock('famous', 'A household name');
    if (p.assets >= 1000000) ctx.unlock('rich', 'A million in assets');
  }

  String _yearLine(SimContext ctx) {
    final p = ctx.persona;
    final party = ctx.parties.playerParty?.name ?? 'no party';
    return '${ctx.year}: ${p.office.title} for $party, approval ${p.approval}, '
        'party standing ${ctx.parties.standing}.';
  }

  void _closeTheBook(SimContext ctx, {required bool dead}) {
    final legacy = ctx.legacy;
    final p = ctx.persona;
    final age = p.age(ctx.year);
    legacy.gameOver = true;
    legacy.gameOverReason = dead ? 'death' : 'retirement';

    final verdict = legacy.score > 220
        ? 'one of the defining figures of the era'
        : legacy.score > 140
            ? 'a serious operator who mattered'
            : legacy.score > 70
                ? 'a competent career politician'
                : legacy.score > 30
                    ? 'a minor figure in a long government'
                    : 'a footnote, and not a long one';

    legacy.epitaph = dead
        ? '${p.name} died at $age. Read the record: $verdict.'
        : '${p.name} retired at $age, $verdict.';

    legacy.historyBook.add(
      '${ctx.year}: ${p.name} leaves public life. ${p.office.title} at the end, '
      '${legacy.billsPassed} bills passed, ${legacy.electionsWon} elections won, '
      'final approval ${p.approval}.',
    );

    ctx.emit(EventTypes.gameOver, data: {
      'dead': dead,
      'score': legacy.score,
      'age': age,
      'bills': legacy.billsPassed,
      'wins': legacy.electionsWon,
    }, because: legacy.gameOverReason);
    ctx.note(legacy.epitaph!, cause: 'end of the run');
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    switch (event.type) {
      case EventTypes.death:
        if (event.flag('heir') || ctx.state.heirTookOverTick == ctx.tick) return;
        ctx.persona.alive = false;
        if (!ctx.legacy.gameOver) _closeTheBook(ctx, dead: true);
      case EventTypes.retired:
        ctx.persona.retired = true;
      case EventTypes.electionWon:
        break;
      case EventTypes.gameOver:
        break;
      default:
        break;
    }
  }
}

extension LegacySnapshot on LegacyState {
  String get summary => epitaph ?? 'Still going.';
}
