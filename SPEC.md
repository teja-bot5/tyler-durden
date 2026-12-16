# Spec: Tyler Durden

Companion: the **Design** section of `README.md` (look and feel). This file covers what the app
does and how it is built. If the two ever disagree on behaviour, this file wins; on look and feel,
the README's Design section wins.

## Assumptions (correct these before building)

1. Android only. Min SDK 26 (Android 8.0), target the latest stable SDK the Flutter toolchain supports.
2. Single user, single device. No accounts, no login, no cloud sync, no backend.
3. Each user brings their own free ElevenLabs API key and voice ID, entered in Settings.
4. "Tyler decides" never delivers between 23:00 and 08:00 local time.
5. Voice messages are capped at 2 minutes, text messages at 1,000 characters (keeps free credits usable).
6. App ID `io.github.<github-username>.tyler`, repo name `tyler-durden`, code licence MIT, fonts OFL.

---

## Objective

A personal app where you leave voice or text messages for your future self, and "Tyler" (your alter
ego) brings them back later, either at a random moment you don't know or at a time you pick. When he
brings one back you get a notification; tapping it opens a separate arrival screen with only that
message, and you play it with one tap, in Tyler's voice.

**User:** the author first, then anyone who downloads the APK from GitHub Releases.

**Success looks like:** you record something on Monday, forget about it, and on some evening next
week your phone buzzes with "Tyler", and you hear your own words in his voice.

### User stories
- As a user, I can record a voice message or write a text message, and it is saved on my phone.
- As a user, after saving, I choose one of: **Let him decide** (pick a window: 3 days, 1 week,
  2 weeks, 1 month; he picks a random moment inside it), **Pick a time** (exact date and time), or
  **Just keep it** (never delivered).
- As a user, I can open and replay any message at any time. Nothing is sealed.
- As a user, I can reschedule or delete a message (delete has Undo).
- As a user, when a message is due, I get a notification from "Tyler"; tapping it opens the arrival
  screen for that message only. One tap plays it.
- As a user, after it plays I can mark it "Still true" (stays on Home) or "Let it go" (marked done).
- As a user, voice messages are turned into Tyler's voice when I save them (if I have a key and
  internet), so playback later works offline. Without a key or internet, I hear my own voice pitched
  down instead.
- As a user, in Settings I enter my ElevenLabs API key and Tyler voice ID, and can trigger a test
  arrival in 2 minutes.

---

## Tech Stack

| Concern | Choice | Why |
| --- | --- | --- |
| Framework | Flutter (latest stable), Dart null-safe | One codebase, fast UI work |
| State | `flutter_riverpod` | One approach app-wide, logic out of widgets |
| Routing | `go_router` | Deep links from notifications (`/arrival/:id`) |
| Local DB | `drift` + `sqlite3_flutter_libs` | Typed queries, migrations |
| Record audio | `record` (AAC-LC `.m4a`, 44.1 kHz mono) | Maintained, simple API |
| Play audio | `just_audio` | Supports `setPitch` on Android for the offline voice |
| Notifications | `flutter_local_notifications` + `timezone` + `flutter_timezone` | Exact scheduled notifications that survive reboot |
| Permissions | `permission_handler` (mic); notification and exact-alarm requests via `flutter_local_notifications` | Ask at the moment of need |
| Secrets | `flutter_secure_storage` | API key never in plain prefs or code |
| HTTP | `http` | Two ElevenLabs calls only |
| Files | `path_provider` | App documents dir for audio |
| IDs | `uuid` | Message ids |
| Haptics | Small `MethodChannel` to Android `HapticFeedbackConstants` (CONFIRM, REJECT, CLOCK_TICK, LONG_PRESS) | Flutter's built-ins lack CONFIRM/REJECT |

Adding any package not in this table: ask first.

---

## Core behaviour

### Data model (drift table `messages`)
| Field | Type | Notes |
| --- | --- | --- |
| `id` | text (uuid) | primary key |
| `kind` | `voice` \| `text` | |
| `createdAt` | datetime | local |
| `text` | text, nullable | text message body, or transcript of a voice message |
| `originalAudioPath` | text, nullable | voice only |
| `durationMs` | int, nullable | voice only |
| `tylerAudioPath` | text, nullable | ElevenLabs output `.mp3` |
| `voiceStatus` | `none` \| `pending` \| `ready` \| `offline` \| `failed` | |
| `voiceError` | text, nullable | one-line reason |
| `deliveryMode` | `keep` \| `exact` \| `random` | |
| `windowDays` | int, nullable | random mode only |
| `deliverAt` | datetime, nullable | computed for `random`; never shown in UI for `random` |
| `notificationId` | int, nullable | stable int derived from the row, used to cancel/reschedule |
| `deliveredAt` | datetime, nullable | set when the notification fires or arrival opens |
| `outcome` | `stillTrue` \| `letGo`, nullable | after arrival |

### "Let him decide" scheduler (pure Dart, unit-tested)
- Input: `now`, `windowDays`, `Random`.
- Output: a `deliverAt` uniformly random in `[now + 12h, now + windowDays]`, then moved out of quiet
  hours: anything between 23:00 and 08:00 is shifted to a random minute between 08:00 and 22:59 on
  the next allowed day, staying inside the window where possible.
- Seedable `Random` for tests. Tests cover bounds, quiet hours, DST-free local time, and 1,000 random
  draws all inside the window.

### Notifications
- Channel id `tyler`, name "Tyler", high importance.
- Title "Tyler". Body built from data: "He has something from {d MMM}. {m:ss}." for voice, "He has
  something from {d MMM}." for text. Never the message content.
- Scheduled with `zonedSchedule` and `AndroidScheduleMode.exactAllowWhileIdle`. If exact alarms are
  not permitted, use `inexactAllowWhileIdle` and mark the slip "He may be a few minutes late".
- Payload is the message id. Tap → `/arrival/:id`. Handle cold start through
  `getNotificationAppLaunchDetails`.
- Reschedule and delete cancel the old notification id first.
- Boot persistence: rely on the plugin's boot receiver (declare it in the manifest per plugin docs).

### Tyler's voice pipeline (runs when a message is kept)
1. Voice message: send the `.m4a` to ElevenLabs Speech-to-Text (`POST /v1/speech-to-text`, model
   `scribe_v1`), store the transcript in `text`.
2. Send `text` to ElevenLabs Text-to-Speech (`POST /v1/text-to-speech/{voice_id}`, model per the
   current ElevenLabs docs for the free plan), save the returned `.mp3` as `tylerAudioPath`.
3. Text message: skip step 1.
4. Status on the slip: `pending` → `ready`. No key, no voice ID or no network → `offline`.
   HTTP error → `failed` with a one-line `voiceError`, and a "Try again" action on the slip.
5. Runs in the foreground right after keeping. Any `pending` rows are retried on next app start.
   No background workers.
6. Offline voice = `just_audio` playback of the original with `setPitch(0.82)`. No file processing.
7. The API key is read from secure storage at call time, sent only in the `xi-api-key` header, never
   logged. Credits are the user's own; a 402 response shows "Out of free credits this month. He'll use
   your voice."

Check the ElevenLabs endpoints and model ids against their current docs before coding the client.

### Personal portrait vs public mark
- `assets/private/` is declared in `pubspec.yaml`, contains a committed `.gitkeep`, and everything else
  in it is git-ignored.
- `--dart-define=TYLER_PORTRAIT=true` uses `assets/private/portrait.png` as the mark (personal build).
- Default (public) uses The Burn, drawn in code.

---

## Commands

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # drift codegen
dart format .
flutter analyze
flutter test
flutter test --update-goldens test/golden                  # regenerate screen goldens
flutter run                                                # debug on a connected phone
flutter build apk --release                                # public build
flutter build apk --release --dart-define=TYLER_PORTRAIT=true   # personal build
```

## Project Structure

```
lib/
  main.dart
  app.dart                     → MaterialApp.router, theme, router
  core/
    theme/                     → tokens (inks, type, spacing, radii) from README → Design
    router/                    → go_router config, /, /record, /write, /message/:id, /arrival/:id, /settings
    haptics/                   → MethodChannel wrapper
    widgets/                   → burn, tape, slip, overprint, stencil text
  features/
    messages/{data,domain,presentation}
    record/presentation
    write/presentation
    delivery/{domain,data}     → scheduler, notification service
    voice/{data,domain}        → ElevenLabs client, pipeline
    arrival/presentation
    settings/{data,presentation}
android/app/src/main/kotlin/…  → haptics channel
assets/fonts/                  → Archivo, ArchivoExpanded, IBMPlexMono, OFL.txt
assets/private/.gitkeep
test/                          → unit + widget tests
test/golden/                   → 360x800 screenshots of every screen and state
.github/workflows/release.yml
SPEC.md  README.md  LICENSE
```

## Code Style

- `dart format`, `flutter_lints` (or `very_good_analysis` if already chosen), zero analyzer warnings.
- Widgets are small `const` classes; no helper methods returning widgets.
- No colour, font size or spacing literal outside `core/theme`.
- Repositories own all IO; widgets read providers only.

```dart
final messageListProvider = StreamProvider<List<Message>>((ref) {
  return ref.watch(messageRepositoryProvider).watchAll(); // newest first
});

class Slip extends StatelessWidget {
  const Slip({super.key, required this.message, required this.onTap});
  final Message message;
  final VoidCallback onTap;
  // tile colour from state, your words in grotesk, state in words
}
```

## Testing Strategy

- **Unit:** scheduler (bounds, quiet hours), message repository (drift in-memory), voice pipeline
  with a fake HTTP client (success, 401, 402, timeout, offline), notification body builder.
- **Widget:** Home empty/populated, Record states, Arrival before/playing/after, Settings.
- **Golden:** every screen and state at 360×800dp, plus 200% font scale for Home
  and Arrival.
- **Manual on device (each slice):** described in the slice's checkpoint.

## GitHub Release pipeline

`.github/workflows/release.yml`, triggered by pushing a tag `v*`:
1. Checkout, set up Java 17 and Flutter stable (`subosito/flutter-action`).
2. `flutter pub get`, codegen, `flutter analyze`, `flutter test`.
3. Decode the signing keystore from a repository secret into `android/app/`, write `key.properties`
   from secrets.
4. `flutter build apk --release` (public build only; the portrait never reaches CI).
5. Attach `tyler-durden-{version}.apk` to the GitHub Release.

Keystore and `key.properties` are git-ignored. The README tells users how to install the APK
(allow installs from unknown sources) and how to get a free ElevenLabs key and voice ID.

## Boundaries

- **Always:** follow the README's Design section; run format, analyze and tests before each commit; keep the API key in
  secure storage; handle loading, empty, error and data on every screen; check `mounted` after awaits.
- **Ask first:** adding a package outside the Tech Stack table; changing the data model after slice 1;
  changing CI; any change to the Design rules.
- **Never:** commit secrets, keystores or the portrait; put the API key in code or logs; add accounts,
  analytics, ads or network calls other than the two ElevenLabs endpoints; ship a button that does
  nothing; use film quotes or the actor's likeness in the public build.

## Success Criteria

1. A voice message recorded and set to "Pick a time" 2 minutes ahead fires a "Tyler" notification on a
   real phone with the app closed, and tapping it opens only that message's arrival screen.
2. "Let him decide" with a 3-day window produces a `deliverAt` inside the window and outside 23:00–08:00
   (unit test with 1,000 draws).
3. With a valid key and voice ID, a 30-second recording comes back in Tyler's voice and plays offline later.
4. With no key or no internet, saving still works and playback uses the pitched-down original.
5. A scheduled message still fires after the phone reboots.
6. Delete shows Undo for 5 seconds and restoring brings back the schedule.
7. No greetings, spinners, custom sheets or stray motion, checked against goldens at 360×800.
8. Pushing tag `v0.1.0` produces a signed APK on GitHub Releases that installs and runs.
9. `flutter analyze` clean, `flutter test` green.

## Open Questions

- GitHub username for the app ID and repo URL.
- Tyler's lines beyond the ones already in the app (to be written during the build).
- Whether to keep the name "Tyler Durden" for the public repo (studio-owned character name) or use a
  different public name with the same app.
