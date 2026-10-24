# Tyler Durden — Design Path

This file is the design brief for building the app. It fixes the identity, the rules and what each
screen must do. It does **not** fix pixel layouts: the builder (Claude Code) designs each screen inside
these rules, then checks it against §9 before moving on.

Mood reference: the proof sheet (style tile, Home, Arrival). Take its inks, type and devices. Do **not**
copy its Home headline ("YOU, 4 TIMES.") or the "Last time you talked" line; both are cut (see §2).

---

## 1. The idea in one line

Your words are typed on paper that ages. His words are stencilled, overprinted and slapped on top.
Same app, two hands. Everything below protects that contrast.

**The app's one job:** say something now, get it back when you've forgotten it.

---

## 2. What is cut, and why

| Cut | Reason |
| --- | --- |
| Count headlines ("You, 4 times", "3 sealed") | A number that drives no decision is a stat for its own sake. |
| Greetings of any kind ("Good evening", "Welcome back") | Fake personalisation. Tyler never greets; he only speaks when he has a reason from the data. |
| Bottom navigation | The app has one place (Home). Settings sits behind the top-bar overflow menu. |
| Custom bottom sheets | Each action gets its own proper pattern (§5). Zero custom sheets in the app. |
| Skeleton loaders and spinners | All data is local and loads instantly. The only real wait (making his voice) is shown on the slip itself. |
| Onboarding carousel and permission wall | Permissions are asked at the moment they are needed (§6). |
| Decorative motion | Only three named moments animate for effect (§7). Everything else is instant or a 150ms fade. |

---

## 3. Identity tokens (fixed)

### Inks
| Token | Hex | Job | Contrast |
| --- | --- | --- | --- |
| `toner` | #0D0C0B | Base ground; his text on light grounds | — |
| `smudge` | #1C1A17 | The one surface step on toner | stock on it 13.3:1 |
| `stock` | #E9E1CD | Paper; your slips; the only text colour on dark | 15.0:1 on toner |
| `aged1` | #DACFB4 | Slip 1–7 days old | toner on it 12.6:1 |
| `aged2` | #C9BC98 | Slip 8–30 days old | 10.4:1 |
| `nicotine` | #B8A66F | Slip older than 30 days | 8.1:1 |
| `soap` | #EFA0B4 | His ground (Arrival) and his tape. Nothing else. | toner on it 9.6:1 |
| `blood` | #8A141C | Overprint pass, record dot, strike. **Never text on dark** (2.05:1) | stock on it 7.3:1 |
| `tube` | #D6EBDD | Scan light and focus ring only. Never text. | — |

No orange. No gradients, glows, glass or shadows anywhere. Every meaning must survive greyscale:
colour is mood, words and shape carry meaning.

### Type (OFL, bundle the font files in the APK, no network fonts)
| Role | Face | Size sp / line height | Use |
| --- | --- | --- | --- |
| Shout | Big Shoulders Stencil Display 900, uppercase | 88+ / 0.84 | His line on Arrival only |
| Display | Big Shoulders Stencil Display 800, uppercase | 32–48 / 0.9 | His tape, his short lines, the Talk bar label |
| Title | Courier Prime 700 | 20 / 1.25 | Your message's first line in detail views |
| Body | Courier Prime 400 | 16 / 1.45 | Your words everywhere |
| Note | Courier Prime 400 | 13 / 1.35 | Dates, durations, status. Sentence case. |

Rule: **you are always Courier, he is always stencil.** Never mix them inside one line.

### Space, shape, targets
- Spacing scale 4 · 8 · 12 · 16 · 24 · 32 · 48 · 72 dp. Outer margin 20dp. Nothing off-scale.
- Your shapes: 20dp radius (slips), 28dp top corners on the one dialog that needs it.
- His shapes: 0dp. Tape, Arrival, the Talk bar.
- Every target ≥ 48dp. The record control ≥ 88dp.

---

## 4. Signature devices (each with a ban)

| Device | What it is | Allowed | Banned |
| --- | --- | --- | --- |
| The Overprint | His Shout printed twice; second pass in `blood`, 4dp down-right | Arrival Shout | Your text, body copy, buttons, any second place on a screen |
| The Tape | `soap` strip at −4° carrying his first-person line, laid across your content | Home, once, only when its line is true (§8) | Over a control; more than one per screen; as decoration |
| Paper ages | Slip tone follows real age: stock → aged1 → aged2 → nicotine | Your slips | His surfaces. Age is also printed as text, never colour alone. |
| The Burn | Stippled circle, solid core, dots scattering out | Arrival play control; Home status mark while he holds something | Decoration anywhere else; as a generic icon |
| The Strike | A `blood` line through one old line of yours | Arrival end state, on the line he is calling out | Text you are editing; navigation; more than one per screen |
| The Crop | His Shout runs off the right edge mid-letter | Arrival Shout (88sp+) | Your words; left or top edges; anything below 88sp |

If a screen uses more than two devices, remove one. Restraint is the identity.

---

## 5. Interaction patterns (one pattern per kind of action, everywhere)

| Kind of action | Pattern | Never |
| --- | --- | --- |
| Create (talk, write) | Full-screen route, opened from the Talk bar or "or write it down" | A sheet or dialog |
| Choose when he brings it back | Inline step at the end of the create route: "Let him decide" (primary), "Pick a time", "Just keep it" | A separate settings screen |
| Pick an exact time | The platform Material date and time pickers | A custom picker |
| Open a message | Tap the slip → detail route | Expanding the slip in place |
| Message actions (reschedule, delete) | Long-press slip → anchored menu; same actions in the detail route's overflow | A bottom sheet |
| Delete | Immediate, with a 5s Undo snackbar | A confirmation dialog |
| Leave while recording | Back stops recording and shows one inline choice: "Keep it" / "Throw it away" | Losing audio silently |
| Settings | Top-bar overflow (⋮) → Settings route | A tab, a drawer |

Same action, same behaviour, on every screen. If a new case appears, map it to a row above.

---

## 6. Platform conventions (Android)

- Edge-to-edge. Status-bar icons: light on `toner` screens, dark on `soap` (Arrival).
- Predictive back on every route. Arrival peels back to Home.
- Keyboard: the write route resizes with the IME. The primary action stays visible above the keyboard.
- Permissions at the moment of need, each with one sentence of why, in your voice:
  - Microphone: first tap on Talk.
  - Notifications (Android 13+): first time a message is set to come back.
  - Exact alarms: same moment, via the system settings intent if not granted. If refused, say so on
    the slip ("He may be a few minutes late") and use inexact scheduling.
- Notification: one channel named "Tyler". Title "Tyler". Body from real data, e.g. "He has
  something from 13 Oct. 0:42." Tapping opens **only** the Arrival route for that message (deep link
  by id). Back from there goes to Home.
- Scheduled messages survive a reboot (reschedule on boot).
- System font scale up to 200% must not break layouts. Shout may crop more; body text must reflow.

---

## 7. Motion (three moments, everything else quiet)

| Moment | When | What | Time | Reduce motion |
| --- | --- | --- | --- | --- |
| Splice | Cold start only, never on resume | Two frames of the mark inverted, black, the burn grows dot by dot, hard cut to Home | ≤ 1.0s, tap skips | Straight to Home |
| Scan | Arrival opens | A `tube` photocopier bar prints the screen top to bottom in 18 stepped frames; Shout slams in 2 frames; blood pass lands one frame late and settles | 720ms + 200ms | 200ms fade |
| Landing | A new message is kept | The new slip drops onto the stack; if the tape's line changes, the tape slaps in 2 frames | 300ms + 160ms | Instant |

Everything else: no motion, or a 150ms fade. Route changes use the platform default. Your things
move with M3 emphasized-decelerate easing; his things move in stepped frames. One flash total
(Splice), well under the three-flashes-per-second limit.

---

## 8. Screens: what each must answer

For each screen: the one question, the biggest thing, the one action, the screenshot moment, the
states it must handle. The builder designs the layout.

### Home
- **Question:** what do I want to say now?
- **Biggest:** the Talk bar (stock fill, 64dp, stencil "TALK TO HIM", blood record dot), in the thumb zone.
- **Secondary:** "or write it down" text link. Top bar: wordmark left, overflow ⋮ right.
- **Below the top bar:** your slips, newest on top, overlapping by one radius, tone by real age.
  Each slip shows only what decides whether to open it: type and duration, the date, your first
  line, and its state in words ("He'll bring it back", "Back Mon 21:40", "Came back 20 Oct", "Kept").
- **Moment:** the tape, only when true. Lines come from data:
  - he is holding n messages → "I'M KEEPING {n} OF THESE."
  - he is holding none → no tape.
- **States:**
  - First run: the frame, the top bar and the Talk bar stay. Where slips will go, one typed line:
    "The first thing you say goes here. He'll hold it until you've forgotten it." No icon, no picture.
  - Many slips: the stack scrolls; the Talk bar stays fixed.
  - Making his voice (§ Record): that slip shows it on itself, the rest of Home is usable.

### Record
- **Question:** am I recording, and is it working?
- **Biggest:** the record control (≥ 88dp) and the live waveform. Timer in Note size.
- **States:** ready → recording (waveform moves with real input) → review (play back, re-record,
  keep) → when does he bring it back (inline step, §5) → back to Home with the Landing moment.
- **Errors:** mic denied (one sentence and a button to the system setting), recording failed
  (keep what was captured, say how long).

### Write
- **Question:** what am I saying?
- **Biggest:** the text itself, typed in Courier on stock, like a slip being filled in.
- **Action:** Keep, above the keyboard, then the same inline "when" step as Record.

### Making his voice (shown on the slip, not a screen)
- Your original is kept and playable at once.
- While his version is being made: the slip's state reads "Making his voice", with the burn mark
  filling dot by dot as an indeterminate mark (no percent we don't have).
- Done: state reads "His voice ready".
- No internet or no key: "No signal. He'll use your voice, made rough." The offline effect is applied.
- API error: one sentence with what failed and "Try again". Never a full-screen error.

### Message (your view)
- **Question:** what did I say?
- **Biggest:** your words (text) or the player (voice), with a switch between "Your voice" and
  "His voice" when both exist.
- **Overflow:** reschedule, delete (§5).

### Arrival
- **Question:** he's here, will I listen?
- **Biggest:** "HE'S HERE." Shout, overprinted, cropped, on `soap`.
- **Context line (from data):** when you said it, at what hour, how long he kept it.
- **Action:** one tap on the burn to play. "Not now" is a quiet text link (the message returns to
  Home marked "Came back {date}").
- **Moment:** the Scan.
- **States:** before play → playing (the burn becomes the progress: dots fill as it plays; tap to
  pause) → after play: his one line, then two equal-weight text choices "Still true" / "Let it go"
  ("Let it go" marks it done; "Still true" keeps it on Home). For a text message he says it in his
  voice if made, else the text is shown typed, large, with the same end state.

### Settings
- A plain list in your voice. Rows: ElevenLabs API key (stored with secure storage, shown masked),
  Tyler voice ID, "Bring one back in 2 minutes" (a test that schedules a real arrival), about and licence.
- No toggles that do nothing. Every row works.

---

## 9. Done means (check every screen before moving on)

Kill list. If a screen shows any of these, it is not finished:

- [ ] A greeting, a count or a stat that drives no decision
- [ ] Bottom navigation, a drawer, or a custom bottom sheet
- [ ] An icon + "Nothing here yet" + button empty state
- [ ] A spinner or skeleton for local data
- [ ] Motion outside the three moments in §7, or any transition over 300ms outside them
- [ ] A haptic outside the table below, or a missing one inside it
- [ ] A button that does nothing or leads nowhere
- [ ] The same kind of action behaving differently from §5
- [ ] Back, status bar, keyboard or permissions not behaving per §6
- [ ] A screen that could belong to any other app (none of §4's devices, no stencil/Courier split)

Haptics table (Android `HapticFeedbackConstants` through a small platform channel; Flutter's
`HapticFeedback.selectionClick` / `heavyImpact` are acceptable fallbacks):

| Event | Haptic |
| --- | --- |
| Recording starts / stops | `CONFIRM` |
| Message kept | `CONFIRM` |
| Delete (with Undo) | `REJECT` |
| Time-window slider steps | `CLOCK_TICK` |
| Arrival opens (once) | one heavy pulse (`LONG_PRESS`) |
| Error | `REJECT` |
| Scroll, navigation, ordinary taps | none |

Also check: all text ≥ 4.5:1 (most pairs here are ≥ 7.3:1); every target ≥ 48dp; nothing breaks at
360×800dp or at 200% font scale; screens read correctly in greyscale; reduce-motion respected.

Verification for the builder: golden screenshots of every screen and state at 360×800dp
(`flutter test --update-goldens`), viewed after each screen is built and compared with this list.

---

## 10. Left to the builder

Exact layouts, the waveform's drawing, the stipple algorithm, component structure, state management,
and Tyler's lines beyond the ones above (written during the build, short, second person, no film
quotes). The portrait logo is for the personal build only; the public build uses The Burn as its mark.
