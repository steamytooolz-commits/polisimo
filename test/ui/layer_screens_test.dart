import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:polisim/app/game_controller.dart';
import 'package:polisim/core/save/save_service.dart';
import 'package:polisim/core/save/save_store.dart';
import 'package:polisim/data/world_factory.dart';
import 'package:polisim/modules/campaign/campaign_state.dart';
import 'package:polisim/modules/offices/office_state.dart';
import 'package:polisim/modules/persona/persona_state.dart';
import 'package:polisim/modules/press/press_state.dart';
import 'package:polisim/ui/screens/campaign_screen.dart';
import 'package:polisim/ui/screens/game_screen.dart';
import 'package:polisim/ui/screens/office_screen.dart';
import 'package:polisim/ui/screens/people_screen.dart';
import 'package:polisim/ui/screens/perks_screen.dart';
import 'package:polisim/ui/screens/person_screen.dart';
import 'package:polisim/ui/screens/press_screen.dart';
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
      playerName: 'Layer Tester',
      seedPhrase: 'layer-screens',
    ));
    controller.state!.guideSeen = true;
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

  void prepareCampaign(GameController controller) {
    final state = controller.state!;
    final wards = List<Ward>.generate(
      6,
      (i) => Ward(
        id: 'w$i',
        name: 'Ward ${i + 1}',
        region: 'Capital District',
        lean: 40 + i,
        turnout: 55,
      ),
    );
    state.campaign
      ..active = true
      ..office = 'councillor'
      ..weeksLeft = 3
      ..polling = 38.4
      ..marginOfError = 2.8
      ..momentum = 24
      ..groundSpend = 3000
      ..endorsements = ['person_leader']
      ..events = [
        CampaignEvent(week: 1, year: state.year, kind: 'debate', headline: 'A good night on television.', impact: 4),
      ]
      ..wards = wards
      ..lastWards = [
        WardResult(
          wardId: 'w0',
          name: 'Harbour',
          share: 44.2,
          turnout: 58,
          winnerPartyId: state.parties.playerPartyId,
          winnerName: 'National Unity Party',
          reason: 'your incumbency held 4 points; the ground game added 2.5',
        ),
        WardResult(
          wardId: 'w1',
          name: 'Northgate',
          share: 31.0,
          turnout: 52,
          winnerPartyId: 'freedom',
          winnerName: 'Freedom Front',
          reason: 'no campaign effort reached this ward',
        ),
      ]
      ..lastSeatsByParty = {state.parties.playerPartyId: 4, 'freedom': 2}
      ..lastWon = true
      ..lastShare = 44.2
      ..lastOffice = 'councillor'
      ..hungParliament = true;
  }

  void prepareOffice(GameController controller, Office office) {
    final state = controller.state!;
    state.persona.office = office;
    state.office
      ..office = office.name
      ..cityBudget = 70
      ..caseworkOpen = 4
      ..caseworkClosed = 9
      ..deptProgress = 30
      ..spillRisk = 44
      ..crises = ['A national fuel shortage']
      ..cabinet = [
        CabinetPost(id: 'finance', title: 'Finance', holderName: 'Ruth Kessler'),
      ];
    state.parties
      ..standing = 60
      ..isLeader = office == Office.partyLeader || office == Office.president;
  }

  void preparePress(GameController controller) {
    controller.state!.press
      ..archive = [
        PressItem(year: 1998, week: 4, outlet: 'The Wire', headline: 'A new face in the party', tag: 'career', tone: 10),
        PressItem(year: 2002, week: 41, outlet: 'Pulse TV', headline: 'Scandal: the second home claims', tag: 'scandal', tone: -40),
      ]
      ..arc = ScandalArc(title: 'The second home claims', stage: 2, weeksOpen: 3)
      ..memoirTitle = 'A Life in Other People\'s Rooms'
      ..memoirAuthor = 'Margit Hale'
      ..memoir = ['I met him in 1998.'];
  }

  group('new screens never overflow', () {
    for (final entry in _sizes.entries) {
      for (final scale in const [1.0, 1.5]) {
        final label = '${entry.key} @ ${scale}x';

        testWidgets('people - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const Scaffold(body: PeopleScreen()),
          );
          expect(find.byKey(const Key('people-list')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('person detail - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const PersonScreen(personId: 'person_rival'),
          );
          expect(find.byKey(const Key('person-detail')), findsOneWidget);
          expect(find.text('WHAT THEY THINK OF YOU'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('campaign room - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const CampaignScreen(),
            prepare: prepareCampaign,
          );
          expect(find.byKey(const Key('campaign-list')), findsOneWidget);
          expect(find.text('THE CAMPAIGN'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text('LAST RESULT'),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('LAST RESULT'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('office mayor - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const OfficeScreen(),
            prepare: (c) => prepareOffice(c, Office.mayor),
          );
          expect(find.byKey(const Key('office-list')), findsOneWidget);
          expect(find.text('CITY HALL'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('office president - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const OfficeScreen(),
            prepare: (c) => prepareOffice(c, Office.president),
          );
          expect(find.text('THE CABINET'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('press archive - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const PressScreen(),
            prepare: preparePress,
          );
          expect(find.byKey(const Key('press-list')), findsOneWidget);
          expect(find.text('THE RECORD'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('perks - $label', (tester) async {
          await pumpScreen(tester, entry.value, scale, const PerksScreen());
          expect(find.byKey(const Key('perks-list')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('game screen with the People tab - $label', (tester) async {
          await pumpScreen(tester, entry.value, scale, const GameScreen());
          await tester.tap(find.text('People').last);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('people-list')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
