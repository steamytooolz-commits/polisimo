import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:polisim/app/game_controller.dart';
import 'package:polisim/core/save/save_service.dart';
import 'package:polisim/core/save/save_store.dart';
import 'package:polisim/data/world_factory.dart';
import 'package:polisim/modules/life/life_state.dart';
import 'package:polisim/ui/screens/family_screen.dart';
import 'package:polisim/ui/screens/life_timeline_screen.dart';
import 'package:polisim/ui/screens/money_screen.dart';
import 'package:polisim/ui/screens/school_screen.dart';
import 'package:polisim/ui/screens/work_screen.dart';
import 'package:polisim/ui/tabs/life_tab.dart';
import 'package:polisim/ui/theme.dart';
import 'package:polisim/ui/widgets/game_scope.dart';

const _sizes = <String, Size>{
  'small 360x640': Size(360, 640),
  'pixel 393x851': Size(393, 851),
  'large 430x932': Size(430, 932),
};

void main() {
  Future<GameController> pumpScreen(
    WidgetTester tester,
    Size size,
    double scale,
    Widget home, {
    void Function(GameController controller)? prepare,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 20);
    addTearDown(tester.view.reset);

    final controller = GameController(SaveService(MemorySaveStore()));
    await controller.newGame(const NewGameConfig(
      playerName: 'Life Tester',
      seedPhrase: 'life-screens',
      startAtBirth: true,
    ));
    prepare?.call(controller);
    await tester.pumpWidget(
      GameScope(
        notifier: controller,
        child: MaterialApp(
          theme: polisimTheme,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return controller;
  }

  void prepareLife(GameController controller) {
    final state = controller.state!;
    final life = state.life;
    life
      ..health = 72
      ..happiness = 64
      ..smarts = 58
      ..looks = 51
      ..reputation = 60
      ..debt = 12000
      ..education = 'university'
      ..grades = 66
      ..job = 'Teacher'
      ..salary = 34000
      ..employed = true
      ..jobLevel = 3
      ..home = 'mortgage'
      ..hobbies = ['music', 'chess']
      ..flags = ['car']
      ..married = true;
    final partner = LifePerson(
      id: 'partner_test',
      name: 'Sam Voss',
      relation: 'spouse',
      birthYear: life.birthYear + 2,
      closeness: 74,
      job: 'Nurse',
    );
    life.people.add(partner);
    life.partnerId = partner.id;
    life.people.add(LifePerson(
      id: 'child_test',
      name: 'Robin Voss',
      relation: 'child',
      birthYear: life.birthYear + 28,
      closeness: 82,
      job: 'Student',
    ));
    life.addLog(life.birthYear + 22, 'You started work as a teacher.', kind: 'work');
    life.addLog(life.birthYear + 28, 'Your child Robin was born.', kind: 'family');
    state.persona.cash = 8400;
    state.persona.fame = 12;
    state.persona.notoriety = 4;
  }

  group('life screens never overflow', () {
    for (final entry in _sizes.entries) {
      for (final scale in const [1.0, 1.5]) {
        final label = '${entry.key} @ ${scale}x';

        testWidgets('life hub - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const Scaffold(body: LifeTab()),
            prepare: prepareLife,
          );
          expect(find.byKey(const Key('life-list')), findsOneWidget);
          expect(find.text('YOUR LIFE'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('family - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const FamilyScreen(),
            prepare: prepareLife,
          );
          expect(find.byKey(const Key('family-list')), findsOneWidget);
          expect(find.text('Sam Voss - spouse'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('school - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const SchoolScreen(),
            prepare: prepareLife,
          );
          expect(find.byKey(const Key('school-list')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('work - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const WorkScreen(),
            prepare: prepareLife,
          );
          expect(find.byKey(const Key('work-list')), findsOneWidget);
          expect(find.text('Teacher'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('money - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const MoneyScreen(),
            prepare: prepareLife,
          );
          expect(find.byKey(const Key('money-list')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('timeline - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const LifeTimelineScreen(),
            prepare: prepareLife,
          );
          expect(find.byKey(const Key('timeline-list')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
