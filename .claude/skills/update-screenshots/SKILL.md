---
name: update-screenshots
description: Retake the app screenshots used by the landing page (docs/assets), the mkdocs documentation and the fastlane Play Store metadata. Use after any change to the Flutter app's UI, or when asked to refresh/update screenshots.
---

# Update screenshots

Podku ships the same set of screenshots in several places. After a UI change, retake the ones that show the
changed screens (when unsure, retake all of them) so the store listing and websites match the app.

## 1. Make sure the emulators are running

Screenshots are taken on two Android emulators, which must already be running:

| Role   | AVD name         | Resolution            |
|--------|------------------|-----------------------|
| Phone  | `Pixel_9_Pro_XL` | 1344x2992 (portrait)  |
| Tablet | `Pixel_Tablet`   | 2560x1600 (landscape) |

Check with:

```bash
for s in $(adb devices | awk 'NR>1 && $2=="device" {print $1}'); do echo "$s $(adb -s $s emu avd name | head -1)"; done
```

**If either emulator is missing, stop and ask the user to start it.** Do not launch emulators yourself. Once
they are up, run `make forward-mcp` so the `android-phone` / `android-tablet` MCP servers can reach them (the
user may need to reconnect the server with `/mcp`).

## 2. Run the current code on both

The emulators must run a debug build of the working tree, not an installed release:

- If the user already has the app running from their IDE, connect through the Dart MCP server (`dtd` →
  `listDtdUris` / `connect`) and hot restart.
- Otherwise start it in the background from the repo root:
  `nix-shell --run 'cd src/main/app && flutter run -d <serial> --debug'`.
  Installing over a release build fails on the signature and Flutter uninstalls it, which wipes the app's
  data. Tell the user if that happens. They can then re-enter the server URL themselves, or confirm that the
  phone's URL is the one to use.

Make sure both are logged in to a server with real subscriptions, and that the screens look the way you want
to show them (scroll positions reset, no open dialogs or keyboard).

## 3. Clean status bar (demo mode)

The shots use Android's demo mode: 12:00, full Wi-Fi, full battery, no notification icons. Use a function,
because zsh won't word-split a command stored in a variable:

```bash
demo() { adb -s "$1" shell am broadcast -a com.android.systemui.demo "${@:2}" >/dev/null; }
for d in <phone-serial> <tablet-serial>; do
  adb -s $d shell settings put global sysui_demo_allowed 1
  demo $d -e command enter
  demo $d -e command clock -e hhmm 1200
  demo $d -e command battery -e level 100 -e plugged false
  demo $d -e command network -e wifi show -e level 4 -e fully true
  demo $d -e command network -e mobile hide
  demo $d -e command notifications -e visible false
done
```

## 4. Shot list

Start playing an episode on the **phone** first (one from "Continue listening" works well), so the mini
player shows on the phone shots and the tablet shows it as a remote player in the side panel ("Pixel phone").

| # | Device | Screen | Files |
|---|--------|--------|-------|
| P1 | phone | Episodes tab, scrolled to top, mini player visible | `phoneScreenshots/1_en-US.png`, `docs/assets/episodes-list.png` |
| P2 | phone | Full now-playing player (opens when playback starts) | `phoneScreenshots/2_en-US.png`, `docs/assets/now-playing.png` |
| P3 | phone | Podcasts tab, grid scrolled to top | `phoneScreenshots/3_en-US.png` |
| P4 | phone | A podcast screen (e.g. LINUX Unplugged): header, actions, episode list | `phoneScreenshots/4_en-US.png` |
| T1 | tablet (landscape) | Episodes tab with the now-playing side panel open | `sevenInchScreenshots/1_en-US.png`, `tenInchScreenshots/1_en-US.png`, `docs/assets/episodes-nowplaying.png` |
| T2 | tablet (landscape) | Podcasts tab, side panel closed (✕), grid scrolled to top | `sevenInchScreenshots/2_en-US.png`, `tenInchScreenshots/2_en-US.png`, `docs/assets/podcasts-grid.png` |

If the UI change adds a screen worth showing, propose adding a shot rather than silently changing the set.
`mkdocs/docs/index.md` and `docs/index.html` reference these files by name.

## 5. Capture

Navigate with the `android-phone` / `android-tablet` MCP tools, then capture with `adb`, not with the MCP
screenshot. The MCP screenshot is low resolution and shows an "MCP controlling" banner while a tool runs:

```bash
.claude/skills/update-screenshots/capture.sh <serial> <scratchpad>/P1.png
```

Read the generated `.preview.jpg` to check each shot: the right screen, nothing mid-animation, no keyboard, no
banner. Watch out for taps near the bottom of the phone screen, because the floating nav bar overlaps list
items there.

## 6. Copy into the repo

Each screenshot goes to all three image trees, which must stay identical:

- `src/main/app/android/fastlane/metadata/android/en-US/images/`
- `mkdocs/docs/images/`
- `docs/documentation/images/` (built mkdocs output, committed)

Also copy the landing page files in `docs/assets/` listed in the table. Check with `git status -- '*.png'`
(28 files when the whole set is redone).

## 7. Clean up

- Pause playback: `adb -s <phone-serial> shell input keyevent KEYCODE_MEDIA_PAUSE`.
- Exit demo mode on both: `adb -s <serial> shell am broadcast -a com.android.systemui.demo -e command exit`.
- Stop any `flutter run` you started, and tell the user if a release install was replaced by a debug build.
