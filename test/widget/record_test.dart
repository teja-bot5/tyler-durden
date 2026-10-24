import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyler/features/messages/data/message_repository.dart';
import 'package:tyler/features/record/data/recorder.dart';
import 'package:tyler/features/record/presentation/record_screen.dart';

import '../support/fakes.dart';
import '../support/harness.dart';

void main() {
  Future<Rig> open(WidgetTester tester, {FakeRecorder? recorder}) async {
    final rig = Rig(recorder: recorder)..live = true;
    await pumpScreen(tester, rig, screen: const RecordScreen());
    return rig;
  }

  testWidgets('ready → recording → review → when → kept', (tester) async {
    final rig = await open(tester);
    expect(find.text('Ready'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Start recording'));
    await settle(tester, 300);
    expect(rig.recorder.recording, isTrue);
    expect(find.text('Recording'), findsOneWidget);
    rig.recorder.emit(0.8);
    await settle(tester, 300);

    await tester.tap(find.bySemanticsLabel('Stop recording'));
    await settle(tester, 300);
    expect(rig.recorder.recording, isFalse);
    expect(find.text('Listen back'), findsOneWidget);
    expect(find.text('Re-record'), findsOneWidget);

    await tester.tap(find.text('Keep'));
    await settle(tester, 300);
    expect(find.text('When does he bring it back?'), findsOneWidget);

    await tester.tap(find.text('Just keep it'));
    await settle(tester, 600);
    final saved = await tester.runAsync(() => MessageRepository(rig.db).all());
    expect(saved!.single.kind, MessageKind.voice);
    expect(saved.single.deliveryMode, DeliveryMode.keep);
    expect(find.byType(RecordScreen), findsNothing);
  });

  testWidgets('let him decide: slider steps, hand it over schedules', (
    tester,
  ) async {
    final rig = await open(tester);
    await tester.tap(find.bySemanticsLabel('Start recording'));
    await settle(tester, 300);
    await tester.tap(find.bySemanticsLabel('Stop recording'));
    await settle(tester, 300);
    await tester.tap(find.text('Keep'));
    await settle(tester, 300);
    await tester.tap(find.text('Let him decide'));
    await settle(tester, 300);
    expect(find.textContaining('Somewhere in the next 1 week'), findsOneWidget);
    await tester.drag(find.byType(Slider), const Offset(-400, 0));
    await settle(tester, 300);
    expect(find.textContaining('Somewhere in the next 3 days'), findsOneWidget);
    await tester.tap(find.text('Hand it over'));
    await settle(tester, 600);
    final m = rig.notifications.scheduled.values.single;
    expect(m.windowDays, 3);
    expect(m.deliveryMode, DeliveryMode.random);
  });

  testWidgets('back while recording stops and offers keep or throw away', (
    tester,
  ) async {
    final rig = await open(tester);
    await tester.tap(find.bySemanticsLabel('Start recording'));
    await settle(tester, 300);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester, 300);
    expect(rig.recorder.recording, isFalse);
    expect(find.text('Keep it'), findsOneWidget);
    expect(find.text('Throw it away'), findsOneWidget);
    expect(find.byType(RecordScreen), findsOneWidget);

    await tester.tap(find.text('Throw it away'));
    await settle(tester, 600);
    expect(find.byType(RecordScreen), findsNothing);
  });

  testWidgets('mic blocked: one sentence and a way to the system setting', (
    tester,
  ) async {
    final rig = await open(
      tester,
      recorder: FakeRecorder(access: MicAccess.blocked),
    );
    await tester.tap(find.bySemanticsLabel('Start recording'));
    await settle(tester, 300);
    expect(
      find.textContaining('The microphone is off for Tyler'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open settings'));
    expect(rig.recorder.settingsOpened, 1);
  });

  testWidgets('recording failed: keeps what was caught and says how long', (
    tester,
  ) async {
    await open(tester, recorder: FakeRecorder(failOnStop: true));
    await tester.tap(find.bySemanticsLabel('Start recording'));
    await settle(tester, 1300);
    await tester.tap(find.bySemanticsLabel('Stop recording'));
    await settle(tester, 300);
    expect(find.textContaining('What was caught is kept.'), findsOneWidget);
    expect(find.text('Keep'), findsOneWidget);
  });
}
