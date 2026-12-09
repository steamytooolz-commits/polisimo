import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:polisim/app/game_controller.dart';
import 'package:polisim/core/save/save_service.dart';
import 'package:polisim/core/save/save_store.dart';
import 'package:polisim/data/world_factory.dart';
import 'package:polisim/modules/legislature/legislature_state.dart';
import 'package:polisim/ui/screens/bill_screen.dart';
import 'package:polisim/ui/screens/map_screen.dart';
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
      playerName: 'Map Tester',
      seedPhrase: 'job-one-screens',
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

  void prepareBill(GameController controller) {
    final state = controller.state!;
    final bill = Bill(
      id: 'bill_ui',
      title: 'The Housing Bill',
      summary: 'Builds homes and annoys the treasury.',
      sponsor: 'Mara Voss',
      sponsorPersonId: 'person_rival',
      category: 'welfare',
      clauses: const ['Rent caps', 'A housing bond'],
      buriedClauses: const ['A clause about gardens'],
      whips: {
        'person_rival': 'against',
        'person_leader': 'for',
      },
      effects: const {'econ.spending': 4},
      introducedTick: state.tick,
      support: 120,
    );
    state.legislature.bills.add(bill);
  }

  group('job one screens never overflow', () {
    for (final entry in _sizes.entries) {
      for (final scale in const [1.0, 1.5]) {
        final label = '${entry.key} @ ${scale}x';

        testWidgets('bill with whips - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const BillScreen(billId: 'bill_ui'),
            prepare: prepareBill,
          );
          await tester.scrollUntilVisible(
            find.text('WHO IS WHIPPING WHAT'),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('WHO IS WHIPPING WHAT'), findsOneWidget);
          expect(find.text('Trade'), findsWidgets);
          expect(tester.takeException(), isNull);
        });

        testWidgets('country map - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const MapScreen(),
            prepare: (c) => c.advanceWeek(),
          );
          expect(find.byKey(const Key('map-list')), findsOneWidget);
          expect(find.text('THE COUNTRY'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('region detail - $label', (tester) async {
          await pumpScreen(
            tester,
            entry.value,
            scale,
            const RegionScreen(regionId: 'region_1'),
            prepare: (c) => c.advanceWeek(),
          );
          expect(find.byKey(const Key('region-list')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
