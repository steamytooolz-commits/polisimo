import 'package:flutter/widgets.dart';

import '../../app/game_controller.dart';

/// Makes the single running [GameController] available to every screen and
/// rebuilds widgets when it notifies.
class GameScope extends InheritedNotifier<GameController> {
  const GameScope({
    super.key,
    required GameController notifier,
    required super.child,
  }) : super(notifier: notifier);

  static GameController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GameScope>();
    assert(scope != null, 'GameScope missing above this widget');
    return scope!.notifier!;
  }

  static GameController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<GameScope>();
    assert(scope != null, 'GameScope missing above this widget');
    return scope!.notifier!;
  }
}
