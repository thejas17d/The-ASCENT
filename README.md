# THE ASCENT — v0.12.0
First-person paranormal survival horror (Godot 4.4, GDScript, Mobile renderer).
Climb Meridian Tower, Mumbai — every floor has rules, and some of them lie.

## Download (automatic builds)
Every push to `main` builds the game on GitHub Actions (`.github/workflows/build.yml`).
- **Phone:** open https://github.com/thejas17d/The-ASCENT/releases/tag/latest-build on your Android phone and tap **TheAscent-phone.apk** (allow *Install unknown apps* for your browser). arm64, debug-signed test build.
- **Windows:** download **TheAscent-windows.zip** from the same page, unzip, run `TheAscent.exe`.
- Each run's files are also kept as an artifact on the run's page (Actions tab, 30 days).

## Run
- Double-click `play.cmd`, or in cmd: `"%USERPROFILE%\.godot\Godot_v4.4.1-stable_win64.exe" --path .`
- Edit: open the folder in the Godot 4.4.1 editor (`~/.godot/Godot_v4.4.1-stable_win64.exe -e --path .`).
- Tests: see `docs/TESTING.md` (426 headless checks incl. an end-to-end playthrough)
- **Android**: plug in a phone with USB debugging and double-click `build_android.cmd` (see `docs/MOBILE_BUILD.md`)
- **Windows build**: `build_windows.cmd` → `build/windows/TheAscent.exe`
- Release status: `docs/RELEASE_CHECKLIST.md` · performance: `docs/PERFORMANCE.md`

## Controls (touch only — a mobile game)
Left half: floating joystick (push to the edge = run) · right half: drag to look · USE · TORCH · CROUCH (toggle) · PHONE · CHALK · DIYA · VOICE · BATT · BAG (top-left) · II pause (top-right) · Android back = pause · HOLD BREATH appears while hiding.
Keyboard + mouse exist only as a development fallback when the project runs inside the Godot editor.

## Current state
**The whole ascent is playable:** Floor G to the roof (8 floors + stairwell interludes), two endings. Real assets: 40 CC0 3D models (Poly Haven), rigged motion-captured characters (Microsoft Rocketbox, MIT) and recorded sound (CC0 / CC-BY) — credits on the title screen, sources in `docs/ASSET_LICENCES.md`. PBR visuals with Low→Ultra/UHD presets, the Supervisor AI, save/checkpoints, dread, items, hiding, pause/settings. Replayability: Night Shift / New Game+, Daily Corridor, hidden Floor 9, a Memories journal (see `docs/REPLAYABILITY.md`). Title menu also has a Supervisor test level. See `docs/DEVELOPMENT_ROADMAP.md`.
Docs: `docs/FLOOR_DESIGN.md`, `docs/GAME_DESIGN.md`, `docs/ARCHITECTURE.md`, `docs/ENEMY_AI.md`, `docs/TESTING.md`, `docs/ASSET_LICENCES.md`.
