# Tyler Durden

**Say something now. Get it back when you've forgotten it.**

You record a voice note or type a few lines. Tyler, your alter ego, holds on to
it. Days or weeks later your phone buzzes with "Tyler", you tap it, and you
hear your own words in his voice.

No account, no cloud, no feed. One screen, one button, and a guy who remembers.

<p>
  <img src="test/golden/goldens/home_slips.png" width="200" alt="Home: your slips, newest on top, with his tape across them">
  <img src="test/golden/goldens/record_recording.png" width="200" alt="Recording with the live waveform">
  <img src="test/golden/goldens/arrival_before.png" width="200" alt="Arrival: HE'S HERE, with the burn to play">
  <img src="test/golden/goldens/arrival_after.png" width="200" alt="After it plays: his line, your old line struck through, Still true or Let it go">
</p>

<p>
  <img src="test/golden/goldens/home_first_run.png" width="200" alt="First run">
  <img src="test/golden/goldens/record_when_decide.png" width="200" alt="Let him decide: pick a window">
  <img src="test/golden/goldens/message_voice.png" width="200" alt="Your message, with Your voice and His voice">
  <img src="test/golden/goldens/settings.png" width="200" alt="Settings">
</p>

These screenshots are the app's golden tests (360×800dp), so they always match
the code.

---

## Install the APK in 3 steps

1. On your Android phone (Android 8.0 or newer), open
   [Releases](https://github.com/teja-bot5/tyler-durden/releases/latest) and
   download `tyler-durden-v….apk`.
2. Open the file. If Android blocks it, tap **Settings** and turn on
   **Allow from this source** for your browser or Files app, then go back.
3. Tap **Install**, then **Open**.

The app works straight away with your own voice. Add an ElevenLabs key (below)
to hear him.

## Make Tyler's voice (free)

Tyler's voice comes from [ElevenLabs](https://elevenlabs.io). You use your own
free account, so it costs you nothing and nobody else sees your words. The free
plan gives a monthly allowance of credits; check
[their pricing page](https://elevenlabs.io/pricing) for the current amount. A
voice message is capped at 2 minutes and a text at 1,000 characters so the
allowance goes a long way.

### 1. Get a free API key

1. Sign up at [elevenlabs.io](https://elevenlabs.io). No card needed.
2. Open **Developers** (bottom of the left sidebar) → **API Keys** →
   **Create API key**.
3. Give it a name like `tyler`. If it asks about permissions, allow
   **Text to Speech** and **Speech to Text**. Nothing else is needed.
4. Copy the key (it starts with `sk_`). You only see it once.

### 2. Design his voice with Voice Design

1. In the left sidebar open **Voices** → **Create a voice** (or **Add a new
   voice**) → **Voice Design**.
2. Describe the voice. Voice Design wants 20 to 1,000 characters. Describe a
   sound, not a person; don't name actors or characters. For example:

   > A man in his mid-thirties with a low, dry, slightly rough American voice.
   > Calm and close to the microphone, unhurried, a little amused, like he is
   > telling you something you already know.

3. Tap **Generate**. You get three previews. Play them and pick the one that
   sounds like him. Not right? Change a few words and generate again.
4. Tap **Save voice** (or **Use voice**), name it `Tyler`, and save.
5. Open **Voices** → **My voices**, find Tyler, open its menu (⋯) and tap
   **Copy voice ID**.

### 3. Give both to the app

Open the app → **⋮** (top right) → **Settings**:

- **Your ElevenLabs key**: paste the `sk_…` key.
- **Tyler's voice ID**: paste the voice ID.

Then tap **Bring one back in 2 minutes**, close the app, and wait for the
buzz.

## How "Let him decide" works

When you keep a message you choose one of three things:

- **Let him decide.** Pick a window of 3 days, 1 week, 2 weeks or 1 month. He
  picks a random moment inside it and never tells you when. He never comes
  back sooner than 12 hours, and never between 23:00 and 08:00. If his pick
  lands in the night, he moves it to a random minute between 08:00 and 22:59
  the next day, staying inside your window. The slip on Home only says "He'll
  bring it back".
- **Pick a time.** Choose the exact date and time with the normal Android
  pickers.
- **Just keep it.** He never brings it back. It stays on Home.

At the moment you pick, he asks permission to send notifications and, if
needed, to use exact alarms. If you refuse exact alarms he still comes, maybe a
few minutes late, and the slip says so. Scheduled messages survive a reboot.

When he comes, the notification only says something like *"He has something
from 13 Oct. 0:42."*. Never your words. Tap it and only that message opens.
One tap on the burn plays it. Afterwards you mark it **Still true** or **Let
it go**. Nothing is sealed: you can open and replay any message any time from
Home.

**His voice.** When you keep a voice note, the app sends it to ElevenLabs
Speech-to-Text, then sends the words to Text-to-Speech with Tyler's voice, and
saves the result on your phone. Playback later works offline. With no key or
no signal you still keep the message, and he plays your own recording pitched
down instead ("made rough").

## Privacy

- Everything stays on your phone: recordings, text, his voice files, the
  schedule. They live in the app's private storage and its SQLite database.
- No account, no analytics, no ads, no backend.
- The app makes exactly two kinds of network call, both to ElevenLabs, and
  only when you keep a message and have set a key: Speech-to-Text and
  Text-to-Speech.
- Your API key is stored with Android's encrypted secure storage. It is only
  ever sent to ElevenLabs, in the `xi-api-key` header, and is never logged.
- Notifications never show your words.
- Uninstalling the app deletes everything. Backup is turned off.

What ElevenLabs does with audio you send them is covered by
[their privacy policy](https://elevenlabs.io/privacy-policy).

---

## Build from source

You need Flutter (stable, 3.47 or newer), the Android SDK and a JDK 17+.

```sh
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

Without signing keys, a local release build is signed with the debug key.
That is fine for your own phone.

### The personal portrait build flag

The public app's mark is **The Burn**, drawn in code. If you want your own
picture as the mark on your own phone:

1. Put a square image at `assets/private/portrait.png`. Everything in
   `assets/private/` except `.gitkeep` is git-ignored, so it never leaves
   your machine.
2. Build with the flag:

   ```sh
   flutter build apk --release --dart-define=TYLER_PORTRAIT=true
   ```

Without the flag, or if the file is missing, the app uses The Burn. CI never
sets the flag, so the portrait never reaches a public release.

### Release signing (maintainers)

Pushing a tag such as `v0.1.0` runs `.github/workflows/release.yml`: analyze,
test, build a signed APK, and attach `tyler-durden-v0.1.0.apk` to a GitHub
Release. It needs four repository secrets (Settings → Secrets and variables →
Actions):

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 upload-keystore.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | the keystore password |
| `ANDROID_KEY_ALIAS` | the key alias, e.g. `upload` |
| `ANDROID_KEY_PASSWORD` | the key password |

Make a keystore once, keep it safe, and never commit it:

```sh
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Then `git tag v0.1.0 && git push origin v0.1.0`.

## How it's built

- Flutter, Riverpod, go_router, drift (SQLite), `record`, `just_audio`,
  `flutter_local_notifications`, `flutter_secure_storage`, `http`.
- [`SPEC.md`](SPEC.md) is the source of truth for behaviour and tech; the
  look is described under **Design** below.
- `lib/core` holds the theme tokens, the haptics channel, and the signature
  widgets (burn, his display, the dot-matrix shout). `lib/features` holds one folder per job:
  messages, record, write, delivery, voice, arrival, settings.
- Tests: unit tests for the scheduler, repository, voice pipeline and
  notification text; widget tests for Home, Record, Arrival and Settings; and
  golden screenshots of every screen and state at 360×800dp, plus 200% font
  scale for Home and Arrival.

## Design

The app is a field recorder for your future self. You talk into it; he
talks back on its display.

- **Two hands.** Your words are set in Schibsted Grotesk on bone. His words
  only ever appear in red Doto dot-matrix, like a recorder's display.
- **Inks.** Graphite `#0E0F11`, bone `#ECE8DE`, his signal red `#FF4458`,
  lilac `#C9C1EE`. Nothing else. No gradients, glows or shadows.
- **Tiles by state.** Your messages stack as rounded tiles: lilac while he
  holds it, red when it has come back and waits for you, bone once settled.
  The state is always printed in words too.
- **The Burn.** A stippled dot circle. It is the play control on Arrival and
  fills dot by dot as he speaks.
- **Arrival stays dark.** "HE'S HERE." lights up in red dots over the faint
  ghost an LED leaves behind.

Mood references (nothing copied): the Braun TG 60 tape recorder (Dieter
Rams, 1963) for ordered, quiet controls; Teenage Engineering's TP-7 field
recorder for a dark body with one small dot display; and dot-matrix
departure boards for how he speaks.

## Licences

- **Code:** MIT. See [`LICENSE`](LICENSE).
- **Fonts:** [Doto](https://github.com/oliverlalan/Doto) and
  [Schibsted Grotesk](https://github.com/schibsted/schibsted-grotesk) are
  bundled in the APK under the SIL Open Font License 1.1. See
  [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt). Both are also listed in the
  app under Settings → About and licences.

"Tyler Durden" is the name of a character in a novel and film owned by others.
This project isn't affiliated with or endorsed by them. It uses no film
quotes, stills or likenesses.

## Contributing

Issues and pull requests are welcome. Before you open a PR:

1. Read **Design** above. Keep it strict: no greetings, no spinners, no
   bottom sheets. He is always red dot-matrix, you are always grotesk.
2. Run `dart format .`, `flutter analyze` (zero warnings) and `flutter test`.
3. If you change a screen, run `flutter test --update-goldens test/golden`,
   look at the new PNGs, and commit them with your change. The `Check`
   workflow does this on every branch push and commits the screenshots.
4. New packages, network calls or data-model changes need an issue first.
   The app talks to ElevenLabs and nothing else.
