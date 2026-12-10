import '../../core/bus/sim_event.dart';
import '../../core/module.dart';
import '../life/life_state.dart';
import '../persona/persona_state.dart';
import 'dynasty_state.dart';

/// Death is not the end of the book.
///
/// If the player has a living child, the run continues as that child. The world
/// stays: the cast, the city, the press archive, the grudges. The new player
/// starts with the family name, a share of the estate and a set of doors that
/// open or close because of what the last generation did.
class DynastyModule extends SimModule {
  @override
  String get id => 'dynasty';

  @override
  int get order => 85;

  @override
  Set<String> get interests => {
        EventTypes.lifeEnded,
        EventTypes.death,
      };

  int _lastTakeoverTick = -1;

  @override
  void onTick(SimContext ctx) {
    if (ctx.dynasty.familyName.isEmpty) {
      ctx.dynasty.familyName = _familyName(ctx.persona.name);
      ctx.dynasty.founderName = ctx.persona.name;
      ctx.dynasty.reputation = ctx.persona.approval;
    }
  }

  String _familyName(String name) {
    final parts = name.trim().split(' ');
    return parts.length > 1 ? parts.last : name;
  }

  @override
  void onEvent(SimContext ctx, SimEvent event) {
    if (event.type != EventTypes.lifeEnded && event.type != EventTypes.death) return;
    if (event.data['heir'] == true) return;
    if (event.type == EventTypes.death && _lastTakeoverTick == ctx.tick) return;
    if (event.type == EventTypes.death && event.data['plot'] != true &&
        event.data['cause'] == null) {
      return;
    }
    final life = ctx.life;
    if (life.alive) return;
    final heir = _heir(ctx, life);
    if (heir == null) {
      ctx.dynasty.heirName = null;
      return;
    }
    _takeOver(ctx, life, heir);
    _lastTakeoverTick = ctx.tick;
    ctx.state.heirTookOverTick = ctx.tick;
  }

  LifePerson? _heir(SimContext ctx, LifeState life) {
    final children = life.children.where((c) => c.alive).toList()
      ..sort((a, b) => a.birthYear.compareTo(b.birthYear));
    if (children.isNotEmpty) return children.first;
    final sibling = life.people
        .where((p) => p.alive && p.relation == 'sibling' && p.age(ctx.year) >= 18)
        .toList();
    if (sibling.isNotEmpty) return sibling.first;
    return null;
  }

  void _takeOver(SimContext ctx, LifeState oldLife, LifePerson heir) {
    final old = ctx.persona;
    final dynasty = ctx.dynasty;
    final estate = (old.cash + old.assets) ~/ 4;
    final age = heir.age(ctx.year);

    dynasty
      ..generation += 1
      ..heirName = heir.name
      ..inherited = estate
      ..reputation = ((dynasty.reputation * 2 + old.approval) / 3).round()
      ..chapters.add(LifeChapter(
        name: old.name,
        born: old.birthYear,
        died: ctx.year,
        rememberedFor: ctx.legacy.epitaph ?? 'A life that ended in ${ctx.year}.',
        score: ctx.legacy.score,
      ));
    if (dynasty.grudges.length < 8) {
      for (final person in ctx.people.enemies.take(2)) {
        dynasty.grudges.add('${person.name} still blames the ${dynasty.familyName} family.');
      }
    }

    old
      ..name = heir.name
      ..birthYear = heir.birthYear
      ..background = 'Child of ${old.name}'
      ..gender = old.gender
      ..region = old.region
      ..health = 82
      ..mentalHealth = 68
      ..stress = 22
      ..cash = estate
      ..assets = 0
      ..fame = (old.fame ~/ 2)
      ..notoriety = (old.notoriety ~/ 2)
      ..criminalRecord = 0
      ..approval = dynasty.reputation
      ..influence = 3
      ..office = Office.citizen
      ..officeSinceYear = ctx.year
      ..termEndsYear = 0
      ..partyRole = null
      ..alive = true
      ..inPrison = false
      ..prisonReleaseWeek = 0
      ..retired = false
      ..skillPoints = 2
      ..perks = []
      ..traits = ['Inherited name', 'Something to prove'];

    ctx.state.life = LifeState(
      birthYear: heir.birthYear,
      health: 82,
      happiness: 64,
      smarts: 50,
      looks: 55,
      reputation: dynasty.reputation,
      education: 'secondary',
      job: 'Student',
      home: 'family home',
      politicsStarted: false,
      lastEventYear: ctx.year,
      log: [
        LifeLogEntry(
          year: ctx.year,
          text: '${heir.name} took over the family story at $age.',
          kind: 'dynasty',
        ),
      ],
    );

    ctx.legacy
      ..gameOver = false
      ..gameOverReason = null
      ..epitaph = null;
    ctx.legacy.historyBook.add(
      '${ctx.year}: ${old.name} died. ${heir.name} took up the ${dynasty.familyName} name at $age.',
    );
    ctx.emit(EventTypes.heirTookOver, data: {
      'name': heir.name,
      'age': age,
      'generation': dynasty.generation,
      'inherited': estate,
    });
    ctx.note('${heir.name} takes over at $age. The family name opens some doors and closes others.',
        cause: 'the ${dynasty.familyName} name');
  }
}
