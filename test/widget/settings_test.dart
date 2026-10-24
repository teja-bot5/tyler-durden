import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:tyler/features/settings/data/settings_repository.dart';
import 'package:tyler/features/settings/presentation/settings_screen.dart';

import '../support/harness.dart';

void main() {
  testWidgets('every row works: key saved masked, voice id, test arrival', (
    tester,
  ) async {
    final rig = Rig()..live = true;
    await pumpScreen(tester, rig, screen: const SettingsScreen());
    expect(find.text('Not set'), findsNWidgets(2));

    await tester.tap(find.text('Your ElevenLabs key'));
    await settle(tester, 400);
    await tester.enterText(
      find.byType(EditableTextFinder.type),
      'sk_1234567890abcd',
    );
    await tester.tap(find.text('Save'));
    await settle(tester, 400);
    expect(find.text('sk_1••••abcd'), findsOneWidget);
    final repo = SettingsRepository(rig.secretStore);
    expect(await tester.runAsync(repo.apiKey), 'sk_1234567890abcd');

    await tester.tap(find.text("Tyler's voice ID"));
    await settle(tester, 400);
    await tester.enterText(find.byType(EditableTextFinder.type), 'voice123');
    await tester.tap(find.text('Save'));
    await settle(tester, 400);
    expect(find.text('voice123'), findsOneWidget);

    await tester.tap(find.text('Bring one back in 2 minutes'));
    await settle(tester, 600);
    final m = rig.notifications.scheduled.values.single;
    expect(m.deliverAt, fixedNow.add(const Duration(minutes: 2)));
    expect(find.text("He'll be back at 21:42."), findsOneWidget);
  });

  testWidgets('about opens the licence page', (tester) async {
    await pumpScreen(tester, Rig(), screen: const SettingsScreen());
    await tester.tap(find.text('About and licences'));
    await settle(tester, 600);
    expect(find.text('Tyler Durden'), findsWidgets);
  });
}

abstract final class EditableTextFinder {
  static const type = EditableText;
}
