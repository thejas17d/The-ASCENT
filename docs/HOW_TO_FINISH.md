# How to finish THE ASCENT

Where the game is (v0.11.0) and every step left between now and a public launch on
Google Play (and optionally PC). Work through the stages in order — each one
depends on the one before. **You** = needs a person (you, testers, your accounts);
**Claude** = can be done in the code by asking for it.

---

## Where you are

| Done | Not done yet |
|---|---|
| All 8 floors + stairwells + hidden Floor 9, two endings | Nobody has played it start to finish by hand |
| The Supervisor AI, dread, hiding, items, saves | Never run on a real phone |
| Real 3D models, mocap characters, recorded sound | Release signing + Play app bundle (AAB) |
| Lighting overhaul, windows/skyline, opening scene | Store listing, privacy policy, content rating |
| Night Shift / New Game+, Daily Corridor, Memories | Payments (free floors + unlock) — not built, by design |
| 376 automated checks, Windows + phone builds | Phone ring / whispers are still synthesised |
| Cloud build: every push makes a downloadable APK | |

Latest test build: https://github.com/thejas17d/The-ASCENT/releases/tag/latest-build

---

## Stage 1 — Play it yourself (1–2 days) · You

The single most important step. Automated tests prove things *work*; only people can
tell you if it's *scary, clear and fun*.

1. Play from **New Game** to an ending on PC (`play.cmd`), then again on your phone.
2. Keep a notes file. For every floor write down:
   - Did you know what to do? Where were you stuck, and for how long?
   - Was it scary, boring, or annoying? Any moment that made you jump?
   - Anything that looked broken: floating objects, see-through walls, wrong text.
3. Note the floor and roughly what you were doing for every bug. Screenshots go in
   `Desktop/Dev/screenshots` — say "check" and they get read.
4. Send the notes over; fixes come back in a batch.

**Done when:** you have reached both endings (ESCAPE and TRUTH) once each.

## Stage 2 — Real phone test (1 day) · You, then Claude

Install the APK from the release link on your phone (and on one older/cheaper phone if
you can borrow one). Check and report:

- [ ] It installs and opens. How long does it take to load?
- [ ] Smoothness on each floor (smooth / slightly choppy / bad). The game drops quality
      by itself if it is too slow — tell us if it says "Graphics lowered".
- [ ] Touch controls: joystick, look, buttons — can your thumbs reach everything?
- [ ] Vibration works; gyro look (Settings) turns the right way.
- [ ] Phone gets hot? Battery drain over 20 minutes?
- [ ] Text readable on the small screen?

Claude then fixes what you find (control layout, phone quality settings, texture sizes).

**Done when:** it runs smoothly on your phone for a full floor with no crash.

## Stage 3 — Outside playtesters (1–2 weeks) · You

5–10 people who haven't seen the game. Don't explain anything — watch or ask them to
record their screen.

- Where do they get lost? (that's where hints or signs are needed)
- Which floor do they quit on?
- Does anyone finish? How long did it take?

Fix the top problems (Claude), then repeat with 2–3 new people.

**Done when:** most testers finish Floor 4 without help and at least a few reach an ending.

## Stage 4 — Final content & polish · Claude (you decide what's in)

Pick what matters most; none of it is required to launch.

- [ ] Fixes from stages 1–3 (always first)
- [ ] Replace the synthesised phone ring / whispers with recordings (record your own on a
      phone, or buy a licensed pack — then send the files)
- [ ] Final name for the game (THE ASCENT / STHIR / FLOOR ZERO / UPAR)
- [ ] Hindi / regional-language subtitles (the fonts already support Devanagari)
- [ ] Remaining box-shaped objects (doors, stairs)
- [ ] Smaller phone download (~60 MB less) with phone-only textures

## Stage 5 — Decide how it earns money · You

Choose one before building the store version:

| Option | Work needed |
|---|---|
| **Free** (portfolio / audience first) | none |
| **Paid** up front (e.g. ₹99–199) | none in code; set price in Play Console |
| **Free floors G–2, one-time unlock** for the rest | Claude adds Google Play Billing; the save/unlock code is already prepared for it |

No real payments get wired in without your explicit go-ahead.

## Stage 6 — Accounts & legal (1–3 days, some waiting) · You

1. **Google Play Console** developer account — one-time $25 fee, identity verification
   (can take a few days). New personal accounts must run a **closed test with at least
   12 testers for 14 days** before they can publish to everyone — plan for this.
2. **Privacy policy** — a simple web page saying the game collects no data and has no
   network features (true today). Claude can write the text; you host it (GitHub Pages works).
3. **Content rating** questionnaire in Play Console (horror themes, no gore, no gambling).
4. Keep `docs/ASSET_LICENCES.md` and the in-game Credits as they are — they already
   cover every third-party asset.

## Stage 7 — Store build (½ day) · Claude, with one step from you

1. **Release key — You run one command, keep the file forever.**
   ```
   "%USERPROFILE%\.android-toolchain\jdk\bin\keytool" -genkeypair -v -keystore theascent-release.keystore -alias theascent -keyalg RSA -keysize 2048 -validity 10000
   ```
   Store the keystore file and its password somewhere safe *outside* the project
   (and a backup copy). **If you lose it you can never update the game on Play.**
   (With Play App Signing, Google holds the final key, but you still need this upload key.)
2. **App bundle (AAB) — Claude:** switch the Android export to the Gradle build, export
   `.aab` signed with the release key, bump the version, and optionally add a CI job that
   builds a signed AAB from GitHub secrets.
3. Windows (optional): add the game icon to the `.exe`.

## Stage 8 — Store listing (1–2 days) · You + Claude

- [ ] App name, short description (80 chars), full description — Claude can draft
- [ ] Icon 512×512, feature graphic 1024×500
- [ ] 4–8 phone screenshots (the capture scripts in `tests/` can make clean ones)
- [ ] Optional 30-second trailer (record gameplay on PC)
- [ ] Category: Game → Adventure (or Puzzle); tags: horror, mystery

## Stage 9 — Launch on Play

1. Upload the AAB to **Internal testing** → install from Play on your phone → check.
2. **Closed testing** with your 12+ testers for 14 days (required for new personal
   accounts). Fix anything they report; upload new versions as needed.
3. Apply for **Production**, then roll out — start at 20 % of users, watch crashes in
   Play Console (Android vitals) for 2–3 days, then 100 %.

## Stage 10 — After launch

- Read reviews and Play Console crash reports weekly; ship fixes as small updates
  (every push to `main` already builds a test APK automatically).
- Optional: PC release on itch.io (quick) or Steam ($100 fee, store page review).
- Optional content updates: new Daily Corridor anomalies, a new floor, extra endings.

---

## Rough timeline

| Week | What |
|---|---|
| 1 | Stage 1–2: you play it, phone test, first fix batch |
| 2–3 | Stage 3: outside testers, second fix batch, Stage 4 picks |
| 3 | Stage 5–6: money decision, Play account, privacy policy, rating |
| 4 | Stage 7–8: release key, AAB, store listing |
| 4–6 | Stage 9: internal → closed test (14 days) → production |

**Realistic launch: about 5–6 weeks from now**, mostly waiting on testers and Play's
14-day closed test, not on code.

## What to ask for next

Short prompts that move this forward:
- "Here are my playtest notes: …" → fix batch
- "Phone test results: …" → phone fixes
- "Make the store build" (after you've made the release key) → Stage 7
- "Write the store listing and privacy policy" → Stage 6/8 texts
- "Add the free-floors unlock with Play Billing" → only if you chose that model
