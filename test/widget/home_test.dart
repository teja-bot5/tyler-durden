import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tyler/core/widgets/tape.dart';
import 'package:tyler/features/messages/data/message_repository.dart';

import '../support/fixtures.dart';
import '../support/harness.dart';

String location(WidgetTester tester) {
  final context = tester.element(find.byType(Navigator).first);
  return GoRouter.of(context).state.uri.toString();
}

void main() {
  testWidgets('first run: one typed line, no tape, Talk bar and write link', (
    tester,
  ) async {
    await pumpScreen(tester, Rig());
    expect(
      find.text(
        "The first thing you say goes here. He'll hold it until you've "
        'forgotten it.',
      ),
      findsOneWidget,
    );
    expect(find.byType(Tape), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Talk to him')), findsOneWidget);
    expect(find.bySemanticsLabel('Write it down'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('populated: tape counts what he holds; states in words', (
    tester,
  ) async {
    await pumpScreen(tester, Rig(messages: slips));
    expect(find.byType(Tape), findsOneWidget);
    expect(find.bySemanticsLabel("I'M KEEPING 3 OF THESE."), findsOneWidget);
    expect(find.text('Back Mon 21:40'), findsOneWidget);
    expect(find.text("He'll bring it back"), findsNWidgets(2));
    expect(find.text('Making his voice'), findsOneWidget);
    expect(find.text('His voice ready'), findsWidgets);
  });

  testWidgets('no tape when he holds nothing', (tester) async {
    await pumpScreen(
      tester,
      Rig(messages: [msg('k', age: const Duration(days: 1))]),
    );
    expect(find.byType(Tape), findsNothing);
    expect(find.text('Kept'), findsOneWidget);
  });

  testWidgets('Talk opens record, the link opens write, ⋮ opens settings', (
    tester,
  ) async {
    await pumpScreen(tester, Rig());
    await tester.tap(find.bySemanticsLabel(RegExp('Talk to him')));
    await settle(tester, 600);
    expect(location(tester), '/record');
  });

  testWidgets('write link and settings menu route', (tester) async {
    await pumpScreen(tester, Rig());
    await tester.tap(find.bySemanticsLabel('Write it down'));
    await settle(tester, 600);
    expect(location(tester), '/write');
  });

  testWidgets('settings sits behind the overflow menu', (tester) async {
    await pumpScreen(tester, Rig());
    await tester.tap(find.byTooltip('More'));
    await settle(tester, 400);
    await tester.tap(find.text('Settings'));
    await settle(tester, 600);
    expect(location(tester), '/settings');
  });

  testWidgets('delete is immediate with a 5s Undo that restores the schedule', (
    tester,
  ) async {
    final rig = Rig()..live = true;
    final repo = MessageRepository(rig.db);
    final m = msg(
      'a',
      kind: MessageKind.text,
      age: const Duration(hours: 1),
      body: 'Say it to her face.',
      mode: DeliveryMode.exact,
      deliverAt: fixedNow.add(const Duration(days: 2)),
    );
    await tester.runAsync(() => repo.put(m));
    await pumpScreen(tester, rig);
    expect(find.text('Say it to her face.'), findsOneWidget);

    await tester.longPress(find.text('Say it to her face.'));
    await settle(tester, 400);
    await tester.tap(find.text('Delete'));
    await settle(tester, 400);
    expect(find.text('Deleted.'), findsOneWidget);
    expect(rig.notifications.cancelled, [1]);
    expect(find.text('Say it to her face.'), findsNothing);

    await tester.tap(find.text('Undo'));
    await settle(tester, 600);
    expect(find.text('Say it to her face.'), findsOneWidget);
    expect(rig.notifications.scheduled[1]!.id, 'a');
  });
}
