@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyler/features/arrival/presentation/arrival_screen.dart';
import 'package:tyler/features/messages/presentation/message_screen.dart';
import 'package:tyler/features/record/presentation/record_screen.dart';
import 'package:tyler/features/settings/presentation/settings_screen.dart';
import 'package:tyler/features/write/presentation/write_screen.dart';

import '../support/fixtures.dart';
import '../support/harness.dart';

Future<void> shot(WidgetTester tester, String name) {
  return expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

List<double> wave() => [
  for (var i = 0; i < 90; i++)
    (0.15 + 0.7 * ((i * 37) % 100) / 100) * (i % 9 == 0 ? 0.3 : 1),
];

void main() {
  group('Home', () {
    testWidgets('first run', (tester) async {
      await pumpScreen(tester, Rig());
      await shot(tester, 'home_first_run');
    });

    testWidgets('slips with tape', (tester) async {
      await pumpScreen(tester, Rig(messages: slips));
      await shot(tester, 'home_slips');
    });

    testWidgets('many slips scroll, Talk bar stays', (tester) async {
      await pumpScreen(tester, Rig(messages: slips));
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await settle(tester, 400);
      await shot(tester, 'home_scrolled');
    });

    testWidgets('exact alarms refused', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips.take(3).toList(), exact: false),
      );
      await shot(tester, 'home_late');
    });

    testWidgets('long-press menu', (tester) async {
      await pumpScreen(tester, Rig(messages: slips));
      await tester.longPress(
        find.text('Call your brother before the weekend. Not a text. Call.'),
      );
      await settle(tester, 400);
      await shot(tester, 'home_menu');
    });

    testWidgets('first run at 200% font', (tester) async {
      await pumpScreen(tester, Rig(), textScale: 2);
      await shot(tester, 'home_first_run_200');
    });

    testWidgets('slips at 200% font', (tester) async {
      await pumpScreen(tester, Rig(messages: slips), textScale: 2);
      await shot(tester, 'home_slips_200');
    });
  });

  group('Record', () {
    Future<RecordScreenState> open(
      WidgetTester tester,
      RecordStage stage, {
      Rig? rig,
    }) async {
      await pumpScreen(
        tester,
        rig ?? Rig(),
        screen: RecordScreen(initialStage: stage),
      );
      return tester.state<RecordScreenState>(find.byType(RecordScreen));
    }

    testWidgets('ready', (tester) async {
      await open(tester, RecordStage.ready);
      await shot(tester, 'record_ready');
    });

    testWidgets('recording', (tester) async {
      final s = await open(tester, RecordStage.recording);
      s.debugShow(elapsed: const Duration(seconds: 17), levels: wave());
      await settle(tester, 200);
      await shot(tester, 'record_recording');
    });

    testWidgets('review', (tester) async {
      final s = await open(tester, RecordStage.review);
      s.debugShow(elapsed: const Duration(seconds: 31), levels: wave());
      await settle(tester, 200);
      await shot(tester, 'record_review');
    });

    testWidgets('when', (tester) async {
      final s = await open(tester, RecordStage.when);
      s.debugShow(elapsed: const Duration(seconds: 31));
      await settle(tester, 200);
      await shot(tester, 'record_when');
    });

    testWidgets('when: let him decide', (tester) async {
      final s = await open(tester, RecordStage.when);
      s.debugShow(elapsed: const Duration(seconds: 31));
      await tester.tap(find.text('Let him decide'));
      await settle(tester, 200);
      await shot(tester, 'record_when_decide');
    });

    testWidgets('when at 200% font', (tester) async {
      await pumpScreen(
        tester,
        Rig(),
        screen: const RecordScreen(initialStage: RecordStage.when),
        textScale: 2,
      );
      await shot(tester, 'record_when_200');
    });

    testWidgets('leaving', (tester) async {
      final s = await open(tester, RecordStage.leaving);
      s.debugShow(elapsed: const Duration(seconds: 12), levels: wave());
      await settle(tester, 200);
      await shot(tester, 'record_leaving');
    });

    testWidgets('mic denied', (tester) async {
      final s = await open(tester, RecordStage.micOff);
      s.debugShow(elapsed: Duration.zero, micBlocked: true);
      await settle(tester, 200);
      await shot(tester, 'record_mic_denied');
    });

    testWidgets('recording failed', (tester) async {
      final s = await open(tester, RecordStage.review);
      s.debugShow(
        elapsed: const Duration(seconds: 12),
        levels: wave().take(40).toList(),
        note: 'Recording stopped at 0:12. What was caught is kept.',
      );
      await settle(tester, 200);
      await shot(tester, 'record_failed');
    });
  });

  group('Write', () {
    testWidgets('empty', (tester) async {
      await pumpScreen(tester, Rig(), screen: const WriteScreen());
      await shot(tester, 'write_empty');
    });

    testWidgets('filled', (tester) async {
      await pumpScreen(
        tester,
        Rig(),
        screen: const WriteScreen(
          initialText:
              'You keep saying next year.\n\nIt is next year. Book the '
              'flight to Lisbon before the end of the month.',
        ),
      );
      await shot(tester, 'write_filled');
    });

    testWidgets('when', (tester) async {
      await pumpScreen(
        tester,
        Rig(),
        screen: const WriteScreen(
          initialText: 'Book the flight to Lisbon.',
          initialStage: WriteStage.when,
        ),
      );
      await shot(tester, 'write_when');
    });

    testWidgets('when at 200% font', (tester) async {
      await pumpScreen(
        tester,
        Rig(),
        screen: const WriteScreen(
          initialText: 'Book the flight to Lisbon.',
          initialStage: WriteStage.when,
        ),
        textScale: 2,
      );
      await shot(tester, 'write_when_200');
    });
  });

  group('Message', () {
    testWidgets('text', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const MessageScreen(id: 'monday'),
      );
      await shot(tester, 'message_text');
    });

    testWidgets('voice with both voices', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips, player: playerAt(0.35, playing: false)),
        screen: const MessageScreen(id: 'came'),
      );
      await shot(tester, 'message_voice');
    });

    testWidgets('making his voice', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const MessageScreen(id: 'fresh'),
      );
      await shot(tester, 'message_making_voice');
    });

    testWidgets('voice failed', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const MessageScreen(id: 'failed'),
      );
      await shot(tester, 'message_failed');
    });

    testWidgets('pick a new time', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const RescheduleScreen(id: 'monday'),
      );
      await shot(tester, 'message_reschedule');
    });
  });

  group('Arrival', () {
    testWidgets('scan mid-print', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const ArrivalScreen(id: 'came'),
        settleMs: 400,
      );
      await shot(tester, 'arrival_scan');
      await settle(tester, 1200);
    });

    testWidgets('before play', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const ArrivalScreen(id: 'came'),
      );
      await shot(tester, 'arrival_before');
    });

    testWidgets('playing', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips, player: playerAt(0.4)),
        screen: const ArrivalScreen(
          id: 'came',
          initialStage: ArrivalStage.playing,
        ),
      );
      await shot(tester, 'arrival_playing');
    });

    testWidgets('after', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const ArrivalScreen(
          id: 'came',
          initialStage: ArrivalStage.after,
        ),
      );
      await shot(tester, 'arrival_after');
    });

    testWidgets('text without his voice', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: [textOnly]),
        screen: const ArrivalScreen(id: 'textonly'),
      );
      await shot(tester, 'arrival_text');
    });

    testWidgets('gone', (tester) async {
      await pumpScreen(
        tester,
        Rig(),
        screen: const ArrivalScreen(id: 'missing'),
      );
      await shot(tester, 'arrival_gone');
    });

    testWidgets('before at 200% font', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const ArrivalScreen(id: 'came'),
        textScale: 2,
      );
      await shot(tester, 'arrival_before_200');
    });

    testWidgets('after at 200% font', (tester) async {
      await pumpScreen(
        tester,
        Rig(messages: slips),
        screen: const ArrivalScreen(
          id: 'came',
          initialStage: ArrivalStage.after,
        ),
        textScale: 2,
      );
      await shot(tester, 'arrival_after_200');
    });
  });

  group('Settings', () {
    testWidgets('list', (tester) async {
      await pumpScreen(
        tester,
        Rig(secrets: {'elevenlabs_api_key': 'sk_4f9a0c1d2e3b9f2c'}),
        screen: const SettingsScreen(),
      );
      await shot(tester, 'settings');
    });

    testWidgets('key dialog', (tester) async {
      await pumpScreen(tester, Rig(), screen: const SettingsScreen());
      await tester.tap(find.text('Your ElevenLabs key'));
      await settle(tester, 400);
      await shot(tester, 'settings_key_dialog');
    });
  });
}
