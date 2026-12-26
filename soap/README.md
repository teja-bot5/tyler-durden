# Tyler, the soap version

Say something to your future self. He wraps it into a bar of soap, keeps it, and pushes it back across the counter when you have forgotten it. Did you do it? Rub the soap until it is gone. Not yet? Give him your excuse. He plays that back to you next time, sooner.

- **Your own voice, from far away.** Only the tone is changed, on the phone, so any language works.
- **What you say is carved into the soap**, word by word as he says it. Telugu comes out in Tinglish and Hindi in Hinglish. The phone works out the language by itself. If it hears a word wrong, fix it by hand.
- **Notes too.** Written ones are read, not spoken.
- **Let him decide, pick a time, or just keep it.** A picked time is exact to the minute, today or up to two years away. If he decides, you only know the latest date.
- **Not sealed.** Open anything early. It still comes back when it was going to.
- **Nothing leaves the phone.** No account, no server, no analytics. Messages live in the app's own storage, so uninstalling deletes them.

## How it is built

| Part | Where |
| --- | --- |
| The counter, the soap, every screen | `www/app.js` (three.js) |
| The room and the person behind the counter | `www/teja.js` |
| Storage, notifications, back key | `www/phone.js` |
| Speech to words, and the language | `www/words.js`, `www/ears.js` |
| Telugu and Hindi script to English letters | `www/roman.js` |
| Android shell (Capacitor) | `android/` |

The page is the app: one WebGL scene, bundled, no network. Capacitor adds what a web page can't do, which is waking you up later. This app has its own id, `io.github.tejabot5.tyler.soap`, so it installs next to the Flutter version and leaves its messages alone.

## Run it

Needs Node 24, Java 21 and the Android SDK.

```sh
npm ci
npm run ears   # the two speech models, 30 MB each
npm run sync
cd android && ./gradlew assembleRelease
```

In a browser: serve `www/` and open it. Everything works there except notifications.

## Who stands behind the counter

His pictures are not in this repo, because it is public and it is a real face. Put them in [`www/me/`](www/me/README.md) before you build. Without them the counter is empty and everything else works.

## Tests

- `python3 test/flow.py` plays the whole app in a browser: record, write, let days pass, get it back, dodge it, throw it away.
- `python3 test/ears.py` plays real Telugu, Hindi and English speakers to the app and counts the letters it gets wrong.
- `node test/phone.mjs` runs the debug APK on an emulator, closes it, and waits for the notification.

GitHub Actions runs all three on every push to this folder.

## Good to know

- Listening is done by [Shruti](https://github.com/udgamlabs/shruti) (Udgam Labs, Apache-2.0) on the Cactus engine (Apache-2.0), inside the phone. Names and fast mixed speech come out wrong sometimes.
- Android only.
- `USE_EXACT_ALARM` keeps notifications on the minute. The Play Store allows it only for alarm and calendar apps, so take it out before publishing there.
- Fonts: Archivo, Gabarito and Noto Sans Telugu, all under the SIL Open Font License.
