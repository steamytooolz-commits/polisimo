import '../../core/bus/sim_event.dart';
import '../../core/decision_card.dart';
import '../../core/module.dart';
import '../persona/persona_state.dart';
import '../relationships/relationship_state.dart';
import 'patronage_state.dart';

/// Jobs for allies: competence versus loyalty, and the cost of both.
class PatronageModule extends SimModule {
  @override
  String get id => 'patronage';

  @override
  int get order => 70;

  @override
  Set<String> get interests => {
        EventTypes.promotionGained,
        EventTypes.ministerResigned,
        EventTypes.electionHeld,
        EventTypes.electionWon,
        EventTypes.fired,
        EventTypes.imprisoned,
      };

  @override
  void onTick(SimContext ctx) {
    final office = ctx.persona.office;
    final rank = office.rank;

    if (rank >= Office.mayor.rank && ctx.patronage.appointments.isEmpty) {
      _seedAppointments(ctx, rank);
    }
    if (rank >= Office.minister.rank && ctx.week % 12 == 0) {
      _addSlot(ctx);
    }

    final vacant = ctx.patronage.appointments.where((a) => !a.filled).length;
    if (vacant > 0 && rank >= Office.minister.rank && ctx.week % 5 == 0) {
      _appointmentCard(ctx);
    }

    // Cronyism slowly becomes visible and costly.
    if (ctx.patronage.cronyism > 55 && ctx.rng.chance(0.02)) {
      final severity = 20 + ctx.patronage.cronyism ~/ 3;
      ctx.emit(EventTypes.cronyExposed, data: {'severity': severity});
      ctx.note('A paper found the list of appointees and their donations.',
          cause: 'cronyism ${ctx.patronage.cronyism}');
      ctx.patronage.cronyism = SimContext.clamp(ctx.patronage.cronyism - 15, 0, 100);
    }
  }

  void _seedAppointments(SimContext ctx, int rank) {
    final slots = rank >= Office.minister.rank
        ? const [
            ['Chief of staff', 'office', '3'],
            ['Agency director', 'agency', '2'],
            ['Press secretary', 'office', '1'],
          ]
        : const [
            ['Council cabinet post', 'council', '1'],
            ['Planning board chair', 'council', '1'],
          ];
    for (final slot in slots) {
      ctx.patronage.appointments.add(Appointment(
        id: ctx.newId('appt'),
        title: slot[0],
        category: slot[1],
        cost: int.tryParse(slot[2]) ?? 1,
      ));
    }
  }

  void _addSlot(SimContext ctx) {
    if (ctx.patronage.appointments.length > 8) return;
    ctx.patronage.appointments.add(Appointment(
      id: ctx.newId('appt'),
      title: ctx.rng.pick(const [
        'Health agency chair',
        'Rail regulator',
        'Procurement chief',
        'Cultural fund director',
      ]),
      category: 'agency',
      cost: 2,
    ));
  }

  void _appointmentCard(SimContext ctx) {
    final vacant = ctx.patronage.appointments.where((a) => !a.filled).first;
    final loyal = ctx.relationships.living
        .where((n) => !n.isHostile)
        .fold<Npc?>(null, (best, n) => best == null || n.loyalty > best.loyalty ? n : best);
    final competent = ctx.relationships.living
        .where((n) => !n.isHostile)
        .fold<Npc?>(null, (best, n) => best == null || n.power > best.power ? n : best);

    final id = 'appt_${ctx.tick}';
    ctx.offerCard(DecisionCard(
      id: id,
      module: this.id,
      category: 'politics',
      title: 'Filling: ${vacant.title}',
      body: 'Two names are on your desk. One will never brief against you. '
          'The other might actually run the place.',
      expiresTick: ctx.tick + 3,
      options: [
        CardOption(
          id: 'loyal',
          label: 'Appoint your loyalist${loyal == null ? "" : " (${loyal.name})"}',
          hint: 'Loyalty secured, delivery suffers.',
          outcome: 'The loyalist got the job. The agency lost three directors in a month.',
          deltas: {'patron.cronyism': 8, 'p.influence': 2, 'p.approval': -1},
          requires: const {'influence': 1},
          emits: [
            {
              'type': EventTypes.appointed,
              'slot': vacant.id,
              'crony': 1,
              'competence': 30,
              'loyalty': 85,
              'holder': loyal?.name ?? 'an old ally',
            },
          ],
        ),
        CardOption(
          id: 'competent',
          label: 'Appoint the competent one${competent == null ? "" : " (${competent.name})"}',
          hint: 'Better government, no loyalty.',
          outcome: 'The competent one took the job and immediately asked for more money.',
          deltas: {'patron.cronyism': -4, 'p.approval': 1, 'p.influence': -1},
          emits: [
            {
              'type': EventTypes.appointed,
              'slot': vacant.id,
              'crony': 0,
              'competence': 75,
              'loyalty': 45,
              'holder': competent?.name ?? 'a technocrat',
            },
          ],
        ),
        const CardOption(
          id: 'delay',
          label: 'Leave it vacant',
          hint: 'No risk now; the agency drifts.',
          outcome: 'The post stayed empty. Decisions were made by nobody in particular.',
          deltas: {'patron.cronyism': -1, 'p.approval': -1},
        ),
      ],
    ));
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    switch (event.type) {
      case EventTypes.appointed:
        final slotId = event.str('slot');
        for (final appointment in ctx.patronage.appointments) {
          if (appointment.id != slotId) continue;
          appointment.holderName = event.str('holder');
          appointment.competence = event.n('competence').toInt();
          appointment.loyalty = event.n('loyalty').toInt();
          appointment.holderNpcId = event.str('holder');
        }
        final crony = event.n('crony') == 1;
        ctx.patronage.jobsHandedOut++;
        if (crony) {
          ctx.patronage.cronyism = SimContext.clamp(ctx.patronage.cronyism + 4, 0, 100);
          ctx.persona.assets += 0;
        }
      case EventTypes.promotionGained:
        if (event.str('to') == 'minister' && ctx.patronage.appointments.isEmpty) {
          _seedAppointments(ctx, Office.minister.rank);
        }
      case EventTypes.ministerResigned:
        final slotId = event.str('slot');
        for (final a in ctx.patronage.appointments) {
          if (a.id == slotId) {
            a.holderNpcId = null;
            a.holderName = 'Vacant';
          }
        }
      case EventTypes.imprisoned:
      case EventTypes.fired:
        for (final a in ctx.patronage.appointments) {
          if (a.holderName == ctx.persona.name) {
            a.holderName = 'Vacant';
            a.holderNpcId = null;
          }
        }
      default:
        break;
    }
  }
}
