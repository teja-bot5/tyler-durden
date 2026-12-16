import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:tyler/core/audio/player.dart';
import 'package:tyler/features/arrival/presentation/arrival_screen.dart';
import 'package:tyler/features/messages/data/message_repository.dart';
import 'package:tyler/features/voice/domain/voice_pipeline.dart';

import '../support/fixtures.dart';
import '../support/harness.dart';

void main() {
  Future<Rig> open(WidgetTester tester, Message m) async {
    final rig = Rig()..live = true;
    await tester.runAsync(() => MessageRepository(rig.db).put(m));
    await pumpScreen(tester, rig, screen: ArrivalScreen(id: m.id));
    return rig;
  }

  final came = slips.firstWhere((m) => m.id == 'came');

  testWidgets('before → playing → after → let it go', (tester) async {
    final rig = await open(
      tester,
      came.copyWith(deliveredAt: const Value(null)),
    );
    expect(find.bySemanticsLabel("He's\nhere."), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    expect(find.textContaining('He kept it 11 days'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Play his message'));
    await settle(tester, 200);
    expect(rig.player.loaded, '/audio/came.tyler.mp3');
    expect(rig.player.pitch, 1);
    expect(find.text('Tap to pause'), findsOneWidget);

    rig.player.set(
      const PlayerState(completed: true, duration: Duration(seconds: 42)),
    );
    await settle(tester, 200);
    expect(find.text("YOU FORGOT.\nI DIDN'T."), findsOneWidget);
    expect(find.text('Still true'), findsOneWidget);
    expect(find.text('Let it go'), findsOneWidget);
    expect(find.text('Tap to hear it again'), findsOneWidget);

    await tester.tap(find.text('Let it go'));
    await settle(tester, 600);
    final m = await tester.runAsync(
      () => MessageRepository(rig.db).get('came'),
    );
    expect(m!.outcome, Outcome.letGo);
    expect(m.deliveredAt, isNotNull);
    expect(find.byType(ArrivalScreen), findsNothing);
  });

  testWidgets('no voice of his: your voice made rough', (tester) async {
    final rig = await open(
      tester,
      came.copyWith(tylerAudioPath: const Value(null)),
    );
    await tester.tap(find.bySemanticsLabel('Play his message'));
    await settle(tester, 200);
    expect(rig.player.loaded, '/audio/came.m4a');
    expect(rig.player.pitch, offlinePitch);
  });

  testWidgets('text he has no voice for: typed large, same end state', (
    tester,
  ) async {
    await open(tester, textOnly);
    expect(find.textContaining('Leave at six on Friday.'), findsOneWidget);
    expect(find.text('Still true'), findsOneWidget);
    expect(find.bySemanticsLabel('Play his message'), findsNothing);
  });

  testWidgets('reduce motion: no scan bar, content fades in', (tester) async {
    final rig = Rig(messages: slips);
    await pumpScreen(
      tester,
      rig,
      screen: const ArrivalScreen(id: 'came'),
      reduceMotion: true,
      settleMs: 300,
    );
    expect(find.text('Tap to play'), findsOneWidget);
  });
}
