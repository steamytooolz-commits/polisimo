import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/difficulty.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import 'media_state.dart';

/// Press, television, social media, and the machinery of scandal.
///
/// Approval is not a stat the player can spend: it is pulled around by the
/// economy, the party, the papers and whatever is currently on the front page.
class MediaModule extends SimModule {
  @override
  String get id => 'media';

  @override
  int get order => 45;

  @override
  Set<String> get interests => {
        EventTypes.billPassed,
        EventTypes.billFailed,
        EventTypes.bribeAccepted,
        EventTypes.electionWon,
        EventTypes.electionHeld,
        EventTypes.riotBrokeOut,
        EventTypes.imprisoned,
        EventTypes.trialVerdict,
        EventTypes.cronyExposed,
        EventTypes.appointed,
        EventTypes.warDeclared,
        EventTypes.terrorAttack,
        EventTypes.protestStarted,
        EventTypes.blackmailUsed,
        EventTypes.infoLeaked,
        EventTypes.scandalExposed,
        EventTypes.death,
      };

  @override
  void onTick(SimContext ctx) {
    if (!ctx.persona.alive) return;
    _outletDrift(ctx);
    _approvalDrift(ctx);
    _scandalDecay(ctx);
    _maybeExpose(ctx);
    if (ctx.week % 2 == 0) _headline(ctx);
    if (ctx.week % 7 == 0) _mediaCard(ctx);
  }

  void _outletDrift(SimContext ctx) {
    for (final outlet in ctx.media.outlets) {
      final biasEffect = outlet.bias / 40.0;
      outlet.relationship = SimContext.clamp(
        outlet.relationship + biasEffect.round() + (ctx.media.pressRelations > 55 ? 1 : -1),
        0,
        100,
      );
    }
  }

  void _approvalDrift(SimContext ctx) {
    final p = ctx.persona;
    final eco = ctx.economy.publicMood * 14;
    final scandal = ctx.media.scandalPressure * 0.45;
    final press = (ctx.media.pressRelations - 45) * 0.22;
    final base = 44 + ctx.parties.standing * 0.12 + p.fame * 0.18 - p.notoriety * 0.3;
    final target = (base + eco + press - scandal).clamp(2.0, 96.0);
    final drift = ((target - p.approval) / 6).round();
    p.approval = SimContext.clamp(p.approval + (drift == 0 ? 0 : drift), 0, 100);
    ctx.parties.playerParty?.support = SimContext.clamp(
      ctx.parties.playerParty!.support +
          ((p.approval - 45) / 90).round() -
          (ctx.media.scandalPressure > 30 ? 1 : 0),
      3,
      70,
    );
  }

  void _scandalDecay(SimContext ctx) {
    for (final scandal in ctx.media.openScandals) {
      if (ctx.rng.chance(0.05)) {
        scandal.resolved = true;
        scandal.consequence = 'The story died down.';
      } else if (ctx.rng.chance(0.12)) {
        scandal.severity = (scandal.severity - 2).clamp(1, 100);
      }
    }
    ctx.media.scandalHeat = SimContext.clamp(
      ctx.media.scandalHeat + (ctx.media.openScandals.isEmpty ? -2 : 0),
      0,
      100,
    );
  }

  void _maybeExpose(SimContext ctx) {
    final p = ctx.persona;
    final corruption = ctx.corruption;
    final cronyism = ctx.patronage.cronyism;
    final risk = 0.002 +
        p.criminalRecord / 2200 +
        corruption.ledgers.where((b) => !b.exposed).length * 0.004 +
        cronyism / 1600 +
        p.notoriety / 2600 +
        corruption.suspicion / 2500;
    if (!ctx.rng.chance(risk * ctx.state.difficulty.scandalMultiplier)) return;

    final severity = (10 + p.criminalRecord / 2.5 + ctx.rng.range(0, 18)).round().clamp(4, 95);
    final title = ctx.rng.pick(_scandalTitles);
    _expose(ctx, title: title, severity: severity, source: 'investigative desk');
  }

  void _expose(SimContext ctx, {required String title, required int severity, required String source}) {
    final scandal = Scandal(
      id: ctx.newId('scandal'),
      title: title,
      severity: severity,
      tick: ctx.tick,
      source: source,
      consequence: 'Under investigation by the press',
    );
    ctx.media.scandals.add(scandal);
    ctx.media.scandalHeat = SimContext.clamp(ctx.media.scandalHeat + severity ~/ 2, 0, 100);
    ctx.media.lastHeadline = title;
    ctx.media.headlineTick = ctx.tick;
    ctx.emit(EventTypes.scandalExposed, data: {
      'title': title,
      'severity': severity,
      'source': source,
      'scandalId': scandal.id,
    }, because: '$source ran the story');
    ctx.note('"$title" - ${ctx.media.outlets.isEmpty ? "the press" : "the front pages"} '
        'turned on you.', cause: 'scandal');
  }

  void _headline(SimContext ctx) {
    final eco = ctx.economy;
    final options = <String>[
      if (eco.inRecession) 'JOBS FEAR AS OUTPUT FALLS',
      if (eco.inflation > 5) 'PRICES CLIMB AGAIN',
      if (ctx.media.scandalPressure > 20) 'MINISTER UNDER PRESSURE',
      'PARLIAMENT RETURNS TO A CROWDED ORDER PAPER',
      'COALITION TALKS DRAG INTO THE NIGHT',
      'LOCAL SERVICES FACE CUTS, COUNCILS WARN',
      'OPINION POLL: NOBODY IS DELIGHTED',
    ];
    ctx.media.lastHeadline = ctx.rng.pick(options);
    ctx.media.headlineTick = ctx.tick;
  }

  void _mediaCard(SimContext ctx) {
    if (ctx.persona.office.rank < 2) return;
    final id = 'media_${ctx.tick}';
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: 'The Sunday interview',
      body: 'A presenter with a reputation for follow-ups wants you on the sofa. '
          'Your press officer has written three possible answers and hates all of them.',
      expiresTick: ctx.tick + 2,
      options: [
        const CardOption(
          id: 'straight',
          label: 'Answer straight',
          hint: 'Press and integrity up. No fireworks.',
          outcome: 'You gave a boring, honest answer. It was clipped and shared anyway.',
          deltas: {'media.press': 4, 'p.integrity': 2, 'p.fame': 1},
        ),
        const CardOption(
          id: 'attack',
          label: 'Attack the interviewer',
          hint: 'Base loves it, press hates it.',
          outcome: 'The clip went viral with your base. The lobby was less impressed.',
          deltas: {'p.fame': 4, 'media.press': -6, 'p.notoriety': 2, 'party.standing': 1},
        ),
        const CardOption(
          id: 'dodge',
          label: 'Dodge into a slogan',
          hint: 'Safe, forgettable.',
          outcome: 'You said the line four times. Nobody remembered it by Monday.',
          deltas: {'media.press': -1, 'p.fame': -1},
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    final m = ctx.media;
    switch (event.type) {
      case EventTypes.billPassed:
        m.pressRelations = SimContext.clamp(m.pressRelations - 1, 0, 100);
        ctx.note('The press asked who really wrote the bill.', cause: 'bill passed');
      case EventTypes.billFailed:
        m.pressRelations = SimContext.clamp(m.pressRelations + 1, 0, 100);
      case EventTypes.bribeAccepted:
        m.scandalHeat = SimContext.clamp(m.scandalHeat + 10, 0, 100);
        if (ctx.rng.chance(0.35)) {
          _expose(ctx,
              title: 'DONOR CASH AND A CLOSED-DOOR MEETING',
              severity: 30 + ctx.rng.range(0, 30),
              source: 'business desk');
        }
      case EventTypes.imprisoned:
        _expose(ctx, title: 'THE FALL OF A MINISTER', severity: 70, source: 'news desk');
        m.pressRelations = SimContext.clamp(m.pressRelations - 15, 0, 100);
      case EventTypes.trialVerdict:
        if (event.flag('guilty')) {
          _expose(ctx, title: 'GUILTY', severity: 65, source: 'court reporter');
        }
      case EventTypes.cronyExposed:
        _expose(ctx, title: 'JOBS FOR FRIENDS', severity: event.n('severity').toInt(), source: 'investigations');
      case EventTypes.riotBrokeOut:
        m.pressRelations = SimContext.clamp(m.pressRelations - 5, 0, 100);
      case EventTypes.warDeclared:
        m.pressRelations = SimContext.clamp(m.pressRelations + 6, 0, 100);
      case EventTypes.terrorAttack:
        m.pressRelations = SimContext.clamp(m.pressRelations - 3, 0, 100);
      case EventTypes.electionWon:
        m.pressRelations = SimContext.clamp(m.pressRelations + 4, 0, 100);
      case EventTypes.blackmailUsed:
        if (ctx.rng.chance(0.4)) {
          _expose(ctx, title: 'WHO IS PRESSURING WHOM?', severity: 28, source: 'political desk');
        }
      case EventTypes.infoLeaked:
        m.scandalHeat = SimContext.clamp(m.scandalHeat + 12, 0, 100);
      case EventTypes.appointed:
        if (event.n('crony') == 1) {
          m.scandalHeat = SimContext.clamp(m.scandalHeat + 6, 0, 100);
        }
      case EventTypes.death:
        m.pressRelations = 60;
      default:
        break;
    }
  }

  @override
  bool handleAction(SimContext ctx, String action, Map<String, Object?> args) {
    switch (action) {
      case 'callEditor':
        if (ctx.persona.influence < 2) return true;
        ctx.persona.influence -= 2;
        ctx.media.pressRelations = SimContext.clamp(ctx.media.pressRelations + 5, 0, 100);
        final outlet = ctx.rng.pickOrNull(ctx.media.outlets);
        if (outlet != null) {
          outlet.relationship = SimContext.clamp(outlet.relationship + 6, 0, 100);
          ctx.note('You called ${outlet.name}. They owe you one.');
        } else {
          ctx.note('You called an editor. They owe you one.');
        }
        return true;
      case 'issueStatement':
        ctx.media.pressRelations = SimContext.clamp(ctx.media.pressRelations + 2, 0, 100);
        for (final s in ctx.media.openScandals) {
          s.severity = (s.severity - 3).clamp(1, 100);
        }
        ctx.note('Your office issued a statement. The heat dropped a little.');
        return true;
      case 'deny':
        for (final s in ctx.media.openScandals) {
          if (ctx.rng.chance(0.5)) {
            s.severity = (s.severity - 6).clamp(1, 100);
          } else {
            s.severity = (s.severity + 5).clamp(1, 100);
          }
        }
        ctx.note('You denied everything. Reporters love a denial.');
        return true;
      default:
        return false;
    }
  }
}

const List<String> _scandalTitles = [
  'MINISTER\'S EXPENSES UNDER SCRUTINY',
  'LEAKED MEMO CONTRADICTS OFFICIAL ACCOUNT',
  'DONOR PAID FOR THE REFURBISHMENT',
  'AIDE RESIGNS OVER "PROCEDURAL FAILURES"',
  'POLICE OPEN FILE ON CONTRACT AWARDS',
  'SECOND HOME, SECOND STORY',
  'THE MEETING THAT WAS NOT MINUTED',
];
