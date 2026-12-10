import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:polisim/app/game_controller.dart';
import 'package:polisim/core/save/save_service.dart';
import 'package:polisim/core/save/save_store.dart';
import 'package:polisim/data/world_factory.dart';
import 'package:polisim/modules/cast/cast_state.dart';
import 'package:polisim/ui/screens/activities_screen.dart';
import 'package:polisim/ui/screens/city_screen.dart';
import 'package:polisim/ui/screens/crime_screen.dart';
import 'package:polisim/ui/screens/dirt_screen.dart';
import 'package:polisim/ui/screens/inbox_screen.dart';
import 'package:polisim/ui/screens/plots_screen.dart';
import 'package:polisim/ui/screens/syndicate_screen.dart';
import 'package:polisim/ui/theme.dart';
import 'package:polisim/ui/widgets/first_run_guide.dart';
import 'package:polisim/ui/widgets/game_scope.dart';

const _sizes = <String, Size>{
  'small 360x640': Size(360, 640),
  'pixel 393x851': Size(393, 851),
  'large 430x932': Size(430, 932),
};

void main() {
  Future<GameController> pump(
    WidgetTester tester,
    Size size,
    double scale,
    Widget home,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 20);
    addTearDown(tester.view.reset);
    final controller = GameController(SaveService(MemorySaveStore()));
    await controller.newGame(const NewGameConfig(
      playerName: 'Cast Tester',
      seedPhrase: 'cast-screens',
    ));
    final state = controller.state!;
    if (state.cast.knownSecrets.isEmpty) {
      final person = state.people.living.first;
      state.cast.addSecret(Secret(
        id: 'secret_ui',
        subjectId: person.id,
        kind: 'bribe',
        text: 'A receipt, a car park and a date that nobody can explain.',
        year: state.year,
        severity: 3,
        holderId: person.id,
        knownBy: [person.id, 'player'],
      ));
    }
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

  final screens = <String, Widget>{
    'Inbox': const InboxScreen(),
    'Dirt': const DirtScreen(),
    'City': const CityScreen(),
    'Crime': const CrimeScreen(),
    'Plots': const PlotsScreen(),
    'Syndicate': const SyndicateScreen(),
    'Activities': const ActivitiesScreen(),
  };

  for (final entry in screens.entries) {
    for (final size in _sizes.entries) {
      for (final scale in const [1.0, 1.5]) {
        testWidgets('${entry.key} - ${size.key} @ ${scale}x', (tester) async {
          await pump(tester, size.value, scale, entry.value);
          expect(find.byType(ListView), findsWidgets);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final size in _sizes.entries) {
    for (final scale in const [1.0, 1.5]) {
      testWidgets('First-run guide - ${size.key} @ ${scale}x', (tester) async {
        await pump(tester, size.value, scale, const FirstRunGuide());
        expect(find.text('The year button'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('The Inbox'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('reading a message marks it read', (tester) async {
    final controller = await pump(
      tester,
      const Size(393, 851),
      1.0,
      const InboxScreen(),
    );
    expect(controller.state!.cast.unreadCount, greaterThan(0));
    await tester.tap(find.text('Mark read').first);
    await tester.pumpAndSettle();
    expect(controller.state!.cast.unreadCount, lessThan(3));
  });
}
