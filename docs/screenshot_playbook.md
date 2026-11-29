# Screenshot Playbook

> **Verified 2026-07-26** by a full 36-cell sweep for the 1.2 release. The 2026-07-18 refresh,
> ported from the sibling app **Conjugar** and never run, held up in the two places it was
> least sure of: the keyboard probe points (workaround #6) see the keyboard on both devices,
> and the iPad tab coordinates were exactly right *in English*. German needed its own row; see
> *Per-View Navigation Recipes*. Two things did break on first contact, both now fixed in the
> driver: the AppleScript Cmd+K raced a fresh install and killed the sweep through `set -e`
> (workaround #10), and `resolve_ibv_scripts` was resolving to a versioned plugin **cache**
> copy rather than the marketplace clone.

> **Keyboard mechanism replaced 2026-08-01 — ported from Conjugar, NOT yet run here.**
> `Cmd+K` ("Toggle Software Keyboard") stopped working on this toolchain (Xcode 26.3); the
> driver now attaches and detaches the **hardware** keyboard instead, and that turns the two
> quiz recipes into a small state machine because `axe`'s Cmd+V paste needs the opposite
> state from the one that shows the keyboard. See **workaround #17**, which is where the
> whole thing is explained. It was found and verified end to end in Conjugar's 2026-08-01
> sweep; here it is a careful port, checked against this app's `QuizView` (the answer field
> is `quiz_answer_field` and is focused by `Quiz.start()`, so the removed tap really was
> redundant) and syntax-checked, but **no Konjugieren cell has been shot with it**. Shoot
> `--view quiz_mid` first and look at the PNG before trusting a full sweep.

Captures App Store screenshots for Konjugieren via `scripts/take_screenshots.sh`. The driver carries the calibration values, per-view navigation, and the workarounds inline as comments; this playbook is the prose-and-procedure wrapper around it.

## Scope

App Store screenshots only — 9 views × 2 languages × 2 devices = 36 PNGs. Not a general-purpose iOS screenshot framework. The capture spec lives in [`plans/screenshot.md`](../plans/screenshot.md).

## Prerequisites

- macOS with Xcode 26+ and the iOS 26.3+ simulator runtime installed.
- `axe` CLI on PATH (see `ios-build-verify` SKILL.md for installation).
- **Simulator.app running — the driver now handles this itself.** `ensure_simulator_app`
  launches it when absent, and `assert_framebuffer_live` refuses to run against a device that
  renders black (workaround #18). Both run in a preflight pass *before* `build_app.sh`, so a
  dead simulator costs seconds instead of a wasted build. You no longer have to remember to open
  Simulator first; leaving it open is still the best state to run in, since the keyboard steps
  need its menu bar.
- `ios-build-verify` skill installed; resolve its scripts directory once per session, scoped to
  the marketplace clone as CLAUDE.md requires:
  ```bash
  export IBV_SCRIPTS=$(dirname "$(find ~/.claude/plugins/marketplaces -path '*ios-build-verify*' -name build_app.sh 2>/dev/null | head -1)")
  ```
  Scoping matters: the broader `~/.claude` glob also reaches
  `plugins/cache/ios-build-verify/<version>/`, which held both 0.2.1 and 0.3.1 on this machine
  and is shared with Josh's other apps. `find` does not guarantee directory order, so an
  unsorted `head -1` there picks a version essentially at random. The driver's own
  `resolve_ibv_scripts()` had this bug until 2026-07-26 and was building the App Store
  screenshots with whichever cached release `find` happened to walk into first.
- macOS Accessibility permission granted to `osascript`. System Settings → Privacy & Security → Accessibility → add `/usr/bin/osascript`. The driver depends on this to click **I/O ▸ Keyboard ▸ Connect Hardware Keyboard** for the `quiz_mid` keyboard (workaround #17; it was a Cmd+K keystroke through 2026-08-01, workaround #6).
- **You can use the Mac during a sweep — with one caveat.** Taps, swipes, captures,
  launches and the pasteboard copy all go through `simctl`/`axe`, which talk to the
  **device**, so they do not care what is frontmost on the host. The exception is the
  keyboard step: Simulator's **menu bar** is the only way to attach/detach the hardware
  keyboard, and AppleScript can only click the menu of the frontmost app. That is a few
  seconds inside `quiz_mid` and `quiz_results` — 4 of the 36 cells, so roughly 8 short
  windows per full sweep. Steal focus during one and the driver logs
  `frontmost is 'X', not Simulator; not touching the menu` and that cell needs a re-shoot.
  It **refuses to act rather than clicking blind**, so the cost is a retry, never a stray
  click into your own app — the guard exists because a stray Cmd+K once launched Fitness on
  the host Mac. It also retries 3×, so a momentary steal usually recovers by itself.
  Observed for real in Conjugar's 2026-08-01 sweep (Safari, then VS Code).
- Two named simulators (see "Simulator Setup" below). Their UDIDs are hardcoded in the driver's `udid_for()`.
- All three kill switches set to `false` (see the next section). Restore them to `true` when the sweep finishes.

## Flip the kill switches first (then restore)

`Konjugieren/Utils/KillSwitches.swift` holds three compile-time kill switches, all ordinarily `true`. **Set all three to `false` before running the driver and restore them afterward.** They are compile-time constants and the driver builds once at start, so they must be flipped *before* launch — flipping one mid-sweep does nothing. (Contrast the `KONJUGIEREN_QUIZ_FIXTURE` flag, which is deliberately runtime because the driver toggles it per-cell.)

| Switch | Effect when `false` | What you get if you forget |
|---|---|---|
| `TipDisplay.tipsEnabled` | `KonjugierenApp` skips `Tips.configure()`. TipKit shows nothing until configured, so every `TipView` and `.popoverTip(_:)` stays hidden with no per-call-site changes. | A tip card can land on any shot. "Try the Quiz" reliably occupies `verb_browse` on a fresh install — that is sweep view #1. Since 2026-11-12 the verb page has two inline tips above its tables, "Red Letters" and then "Keep Scrolling", so a fresh install's first verb shot would carry one too. |
| `OnboardingDisplay.onboardingEnabled` | The first-launch `fullScreenCover` in `KonjugierenApp` never presents. Only that automatic path consults the switch; Settings → **Show Onboarding** ignores it, so the flow stays manually reachable for review. | The welcome tour covers whichever screen was being captured. The driver's Skip interleave (workarounds #2/#11) usually saves you, but it is a race, not a guarantee. |
| `TutorDisplay.tutorUnavailableRowEnabled` | `InfoBrowseView` drops the tutor **unavailability reason row**. Only that row: when the model *is* available the section still renders `TutorRowView`, so the switch cannot hide a working feature. | Both `info_browse` shots carry an "Apple Intelligence…" status row where a feature should be. |

```bash
# before the sweep
sed -i '' -E 's/(tipsEnabled|onboardingEnabled|tutorUnavailableRowEnabled) = true/\1 = false/' \
  Konjugieren/Utils/KillSwitches.swift

# after the sweep — restore
sed -i '' -E 's/(tipsEnabled|onboardingEnabled|tutorUnavailableRowEnabled) = false/\1 = true/' \
  Konjugieren/Utils/KillSwitches.swift

git diff --stat Konjugieren/Utils/KillSwitches.swift   # must be empty when you are done
```

Only `tutorUnavailableRowEnabled` changes a screen the driver navigates *to*; the other two suppress things that appear *over* screens. That is why forgetting the tutor switch produces a consistently wrong `info_browse`, while forgetting the other two produces intermittent damage that is easy to miss in review.

## Quick Start

```bash
scripts/take_screenshots.sh  # all 36 (~30-45 min)
scripts/take_screenshots.sh --device "iPhone 17 Pro Max"  # 18 (one device)
scripts/take_screenshots.sh --lang de  # 18 (German only)
scripts/take_screenshots.sh --view family_browse  # 4 (one view, both devices/langs)
scripts/take_screenshots.sh --device "iPhone 17 Pro Max" --lang de --view quiz_results  # exactly 1 cell
```

The `--device` value is the device-class label (with parens), not the simulator's display name. UDIDs are hardcoded in `udid_for()`; the driver bypasses `_resolve_udid.sh` entirely.

`VIEWS` are: `verb_browse verb_view family_browse family_detail quiz_mid info_browse info_view quiz_results settings`.

## Outputs

The driver writes timestamped PNGs to `docs/screenshots/<timestamp>-<device>-<lang>-<view>.png` (gitignored). One file per cell per run; iterating with `--view` accumulates timestamped versions.

> **Alpha channels — flattened at capture since 2026-07-25.** `axe screenshot` writes
> **RGBA**, and App Store Connect rejects any screenshot with an alpha channel ("Images
> can't include alpha channels or transparencies"). `take_screenshot()` now pipes each
> capture through `magick … -alpha remove -alpha off`. Two consequences: **`magick` is now
> effectively required** (the driver warns and continues without it, producing rejectable
> PNGs), and **`version_2` is non-compliant** — its 36 driver-produced files are RGBA,
> while only the four hand-made `10.png` slots are RGB. Flatten before reusing it.

For App Store Connect upload, copy the latest version of each cell to `docs/screenshots/latest/`.
**Clear it first.** It is a per-release projection, not an accumulating archive: without the
`rm -rf`, a re-shoot leaves the previous release's files sitting beside the new ones (36 became
72 on 2026-07-26), and the numbered-bundle snippet below then depends on `latest/*.png` glob
order to decide which of two candidates wins. That happens to resolve correctly while the
timestamps sort in release order, which is not a property worth betting an upload on. The
timestamped originals stay in `docs/screenshots/` regardless, so nothing is lost.

```bash
rm -rf docs/screenshots/latest && mkdir -p docs/screenshots/latest && \
for view in verb_browse verb_view family_browse family_detail quiz_mid \
            info_browse info_view quiz_results settings; do
  for device in "iPhone-17-Pro-Max" "iPad-Pro-13-inch-(M4)"; do
    for lang in en de; do
      latest=$(ls -t docs/screenshots/*"${device}-${lang}-${view}.png" 2>/dev/null | head -1)
      [[ -n "$latest" ]] && cp "$latest" "docs/screenshots/latest/$(basename "$latest")"
    done
  done
done
```

`ls -t` orders by modification time; the timestamp embedded in the filename matches mtime to the second, so the two ordering schemes agree.

### Per-Release Upload Bundles

App Store Connect's upload dialog takes one (device × locale) at a time and orders screenshots alphabetically by filename. The descriptive `latest/` names — useful as an archive — get in the way at upload time. For each release, project `latest/` into a numbered bundle:

```
docs/screenshots/version_<N>/
├── iPhone_English/{1..9}.png
├── iPhone_German/{1..9}.png
├── iPad_English/{1..9}.png
└── iPad_German/{1..9}.png
```

`<N>` increments per release (`version_2`, `version_3`, …). The row number is the `#` column in the "Per-View Navigation Recipes" table below (1 = VerbBrowseView … 9 = SettingsView). To regenerate after a re-shoot:

```bash
cd docs/screenshots && \
mkdir -p version_<N>/iPhone_English version_<N>/iPhone_German \
         version_<N>/iPad_English  version_<N>/iPad_German && \
for src in latest/*.png; do
  rest="${src##*/}"; base="${rest#????????-??????-}"; base="${base%.png}"
  [[ "$base" =~ ^(iPhone-17-Pro-Max|iPad-Pro-13-inch-\(M4\))-(en|de)-(.+)$ ]] || continue
  case "${BASH_REMATCH[3]}" in
    verb_browse) n=1 ;; verb_view) n=2 ;; family_browse) n=3 ;; family_detail) n=4 ;;
    quiz_mid) n=5 ;; info_browse) n=6 ;; info_view) n=7 ;; quiz_results) n=8 ;; settings) n=9 ;;
  esac
  case "${BASH_REMATCH[1]}" in iPhone-17-Pro-Max) d=iPhone ;; *) d=iPad ;; esac
  case "${BASH_REMATCH[2]}" in en) l=English ;; de) l=German ;; esac
  cp "$src" "version_<N>/${d}_${l}/${n}.png"
done
```

`latest/` stays untouched as the timestamped archive; `version_<N>/` is a regenerable projection — re-running the snippet after a re-shoot produces the same 36 files. If the playbook table ever reorders, edit only the inner `case` block.

## Simulator Setup

The driver targets two specific simulators; both UDIDs are hardcoded in `udid_for()`.

> **Prune check (do this first).** On 2026-07-18 this machine was pruned hard: every iOS 18
> device, every iOS 26.0 device, and all 305 devices on uninstalled runtimes were deleted.
> **Both of this driver's hardcoded UDIDs survived** and sit on iOS 26.3 — hardcoding is what
> saved them, since a name-resolving driver would have had to be re-pointed. But the next prune
> can kill them silently, so confirm before a sweep:
>
> ```bash
> xcrun simctl list devices | grep -E 'E23163FA|E73F9CB3'
> ```
>
> Both must print and neither may be listed under an `Unavailable:` runtime heading. If either
> is missing, recreate it below and copy the new UDID into `udid_for()`.
>
> Note `xcrun simctl delete unavailable` only removes devices whose *runtime is uninstalled*.
> A device on an old-but-installed runtime is "available" and survives that command — which is
> exactly how a stale duplicate can shadow a name lookup in a name-resolving driver. Not an
> issue here (UDIDs are hardcoded), but it is why the sibling Conjugar driver hit trouble.

To recreate either after `simctl erase` or `simctl delete unavailable` removes them:

```bash
RUNTIME=com.apple.CoreSimulator.SimRuntime.iOS-26-3

xcrun simctl create "iPhone 17 Pro Max" \
  com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max \
  "$RUNTIME"

xcrun simctl create "Konjugieren iPad Screenshots" \
  com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M4-8GB \
  "$RUNTIME"
```

**The device-type id changed.** Xcode 26 splits the M4 into 8 GB and 16 GB variants, so the
bare `…iPad-Pro-13-inch-M4` no longer resolves — use `…iPad-Pro-13-inch-M4-8GB` (which is what
the existing sim is). The M4 type is still offered on the 26.3 runtime even though a fresh
Xcode install seeds only an M5, so creating it by hand is the way to get an M4.

After creation, copy the new UDIDs into `udid_for()` in the driver.

**Why paren-free names?** The driver bypasses `_resolve_udid.sh`, so its regex-pattern bug (parens in `TARGET_SIM` break the match — see `Prompts/bug-resolve-udid-regex-special-chars.md` in the `ios-build-verify` repo) doesn't bite this workflow. But other `ios-build-verify` operations against these sims (`tap_tab.sh`, `dismiss_onboarding.sh`, manual `launch_app.sh`) do source it. The iPad's Apple-default name `iPad Pro 13-inch (M4)` contains regex specials; renaming to `Konjugieren iPad Screenshots` keeps everything compatible. The iPhone's default name is already paren-free.

## Clean Status Bar

**New here as of 2026-07-26, ported from Conjugar.** The driver never touches the status
bar, so until now every Konjugieren screenshot shipped with whatever the simulator's clock
happened to read — and on **iPad** with a **date** rendered in the simulator's *system*
language, which is independent of the app's own `-AppleLanguages` override. A sim left on
French stamps `Dimanche 26 juillet` onto German screenshots. Conjugar shipped a bundle with
a live wall-clock (seventeen shots at `14:31`, one re-shot cell at `15:31`) before catching
this, which is what the port is meant to prevent here.

**Use [`scripts/prep_screenshot_sim.sh`](../scripts/prep_screenshot_sim.sh)** once per
(device, language) pair, then shoot that language's nine views:

```bash
scripts/prep_screenshot_sim.sh "iPhone 17 Pro Max" en      # then shoot --lang en
scripts/prep_screenshot_sim.sh "iPad Pro 13-inch (M4)" de  # then shoot --lang de
```

It takes the same device-class labels the driver takes on `--device`, and carries the same
hardcoded UDID map — necessary here, not stylistic, because this repo's sweep sims are
**renamed** (`Konjugieren iPad Screenshots`), so the label is not the simulator's name. If
you re-point `udid_for()` after a prune, re-point the prep script's `case` too; the two are
required to agree.

What it does, in the order that matters, plus proof each step landed:

```
set system language → reboot → RE-APPLY the status bar override → verify
```

**The order is the whole point and it fails silently.** `simctl status_bar override` is
cleared by every shutdown/reboot but survives `uninstall`/`install` and relaunch, while a
system-language change *requires* a reboot. An override applied before the language change
is therefore wiped by it, and that language's shots carry a live clock — which no visual
review flags unless you happen to compare clocks across languages.

Two consequences for how a sweep is driven:

- **One language per boot, on both devices.** The driver shoots both languages in a single
  boot, so invoke it one `--lang` per boot instead (`--device "iPhone 17 Pro Max" --lang en`,
  then the German pass after the next prep run). Keep the device booted for the whole
  language pass so the override survives.
- **Both devices need the language treatment, not just the iPad.** The *date* is iPad-only,
  but the pinned *clock* is locale-formatted: with the identical `--time "9:41"`, `en_US`
  renders `9:41` and `de_DE` renders `09:41`. Treat only one device and the two disagree
  inside the same language.

`--time` takes a bare clock string; `"9:41 AM"` and ISO strings are both rejected as
*"Invalid, non-ISO date/time string"*. Verify by hand with
`xcrun simctl status_bar "$UDID" list`; undo with `… status_bar "$UDID" clear`.

## The Workarounds

Compact reference. The driver's inline comments hold the full WHY for each — cross-references point at the relevant function.

1. **Bash 3.2 compatibility** (`take_screenshots.sh::udid_for, tab_coords_for, scroll_*_for, wait_budget_for`)
   *Symptom:* macOS system bash lacks associative arrays. *Fix:* case-statement lookup functions instead of `declare -A`.

2. **Onboarding race during launch** (`take_screenshots.sh::wait_for_render`)
   *Symptom:* OnboardingView may render before `verb_browse_anchor` on a fresh install. *Fix:* interleave a `Skip`/`Überspringen` AXLabel-tap during the render poll.

3. **SwiftUI identifier propagation** (`take_screenshots.sh::tap_id_first`)
   *Symptom:* SwiftUI propagates `accessibilityIdentifier` to children; `axe tap --id` refuses to disambiguate. *Fix:* parse the matching `AXFrame`s from `describe-ui` and tap the centre of the **largest-area** one.

   **Corrected 2026-07-26: it used to take the first match.** That was justified by "the
   children share the parent NavigationLink's bounds", which is no longer true. An
   `InfoBrowseView` row reports its heading as a separate `AXStaticText` sitting *above* the
   tappable `AXButton` (heading y=846 h=20.5, button y=870.5 h=38 on iPad), and a depth-first
   `[0]` returns the heading. Tapping non-interactive static text does nothing at all, so a
   full sweep captured the Info list in all four `info_view` cells while reporting success.

   Preferring an `AXButton` was tried and is wrong: on iPad the verb row exposes its
   translation and family tag as buttons while the infinitive is static text, so that rule
   tapped "become" instead of "werden" and traded a broken `info_view` for a broken
   `verb_view`. Largest-area holds on every screen, because the element standing for the whole
   row is the widest one, and it reduces to the old behaviour everywhere the old behaviour
   worked.

4. **simctl subcommand naming** (`take_screenshots.sh::disable_review_prompt`)
   *Symptom:* `xcrun simctl pasteboard set` is not a real subcommand. *Fix:* `xcrun simctl pbcopy <UDID>`.

5. **Unicode typing via pasteboard** (`take_screenshots.sh::type_via_pasteboard`)
   *Symptom:* `axe type` lacks HID-keycode mappings for German umlauts and `ß`. *Fix:* paste via `simctl pbcopy` + Cmd+V (`axe key-combo --modifiers 227 --key 25`).

6. **Soft keyboard suppression** (`take_screenshots.sh::set_keyboard_state, keyboard_is_visible`)
   *Symptom:* Simulator forwards host hardware-keyboard events; the soft keyboard is suppressed by default. *Fix (through 2026-08-01):* send Cmd+K via `osascript` (Simulator's "Toggle Software Keyboard"). **Superseded — Cmd+K is inert on this toolchain; the driver now attaches/detaches the hardware keyboard. See workaround #17.** The probe-point half of this entry still stands, and `set_keyboard_state` still depends on it.

   **Corrected 2026-07-18 — the idempotency guard was broken.** It counted AXTree elements
   labelled `space`, which is *always zero*: the keyboard runs in its own process and does not
   appear in a full `axe describe-ui` dump at all. Since Cmd+K is a **toggle** whose state
   persists in Simulator across app launches, the guard never firing means the second
   `quiz_mid` cell of a sweep switches the keyboard back **off** — the four `quiz_mid` shots
   alternate keyboard/no-keyboard, silently, in a run that reports success. `describe-ui
   --point` *can* see the keyboard (same trick as workaround #12 on the StoreKit modal), so
   `keyboard_is_visible` now probes a mid-keyboard coordinate and treats a ≤2-character label
   (`g`) as keys-present. Not the space bar — it reports a blank label, indistinguishable from
   "nothing found". The caller — `set_keyboard_state` since 2026-08-01 — re-checks after
   toggling and warns if it did not land.

   The probe points (`220,760` iPhone / `516,1120` iPad) were validated on iOS 26.3 in
   Conjugar. They are a property of the **device**, not the app, and this driver's two sims are
   the same device types — but they have not been run against *this* app. Verify on first use.

7. **StoreKit modal AX gating** (`take_screenshots.sh::disable_review_prompt`)
   *Symptom:* the "Enjoying Konjugieren?" review modal opaques the AXTree mid-loop. *Fix:* pre-seed `lastReviewPromptDate` to now via `simctl spawn defaults write` so the 180-day cooldown blocks subsequent prompts.

8. **iPhone tab-bar overlap on InfoBrowseView** (`take_screenshots.sh::scroll_info_browse_for, nav_info_view`)
   *Symptom:* `info_row_praesens_indikativ` sits at y≈873 on iPhone, overlapping the tab-bar hit zone (y≈877+). *Fix:* 117pt slow-drag swipe-up before tap.

9. **`axe --id` typeMismatch on iPad** (`take_screenshots.sh::tap_id`)
   *Symptom:* `axe tap --id` and `axe tap --label` throw a Swift `typeMismatch` decoding error in some iPad screen states (e.g., QuizView pre-Start). *Fix:* route all `tap_id` calls through `tap_id_first` (describe-ui + coord-tap) — same path as workaround #3.

10. **Multi-sim window focus** (`take_screenshots.sh::set_keyboard_state`)
    *Symptom:* with both sims booted, Cmd+K hits whichever Simulator window is frontmost. *Fix:* AXRaise the target sim's window by title-substring match before sending the keystroke.

    **The match is by device *family* substring (`iPhone` / `iPad`), so it disambiguates only
    while exactly one simulator per family is booted** — which is what a normal sweep produces.
    Boot a second iPhone or iPad (easy while testing) and AXRaise can raise the wrong window;
    the keystroke lands on a sim that isn't being screenshotted and `quiz_mid` comes out
    keyboard-less. Observed in Conjugar with four windows open. Workaround #6's post-toggle
    check catches it and logs `soft keyboard still not visible after Cmd+K`; if you see that,
    run `osascript -e 'tell application "System Events" to tell process "Simulator" to get name
    of every window'` and shut down extra sims of that family.

    > Conjuguer has since narrowed its match to the **full device name** (`$DEVICE`) rather
    > than the family substring, since Simulator titles windows `<device name> – iOS <version>`
    > and the full name selects exactly one. Worth porting here; not done yet.

    **Fixed 2026-07-26: the keystroke is now gated on Simulator actually being frontmost.**
    The window match above decides *which Simulator window* catches Cmd+K; this guards the
    worse case, where Simulator is not the frontmost **application** at all and the keystroke
    goes to a different program entirely. The three-attempt retry does not help, because
    `keystroke` *succeeds* — it lands wherever focus is, `osascript` returns 0, the retry loop
    sees success and breaks, and the post-toggle check reports only that the keyboard is
    missing, never that the keystroke went elsewhere. Observed in the Conjugar repo on
    2026-07-26, where a stray Cmd+K launched the **Fitness** app on the host Mac while the run
    reported nothing wrong. The guard queries `name of first process whose frontmost is true`
    after the AXRaise; a non-Simulator answer logs the offending app's name and counts as a
    failed attempt rather than firing the keystroke blind.

    Also note the AppleScript's `delay` after `activate` is now **0.5 s** (was 0.2 s): a
    freshly-activated Simulator briefly reports no windows, and the resulting `-1719 "Invalid
    index"` error reads exactly like a missing Accessibility permission. It is not one.

    **Retried 3× and never fatal, since 2026-07-26.** The 0.5 s delay is not always enough: on
    the very first `quiz_mid` cell of a sweep, moments after `simctl install`, the raise
    failed, `ensure_soft_keyboard` returned non-zero, and `set -e` tore down the whole run
    after one screenshot. Sinking a 36-cell sweep over a race is a bad trade against one
    reviewable screenshot, so the AppleScript now retries with a 1 s gap and returns 0
    regardless. A real permission failure exhausts all three attempts and says so, and
    `keyboard_is_visible` reports the actual outcome either way. If you see the warning,
    confirm with:

    ```bash
    osascript -e 'tell application "System Events" to tell process "Simulator" to get name of every window'
    ```

    If that prints your windows, the permission is fine and you saw the race.

11. **Localized onboarding labels** (`take_screenshots.sh::ONBOARDING_LABELS`)
    *Symptom:* the onboarding-Skip button label is localized (`Skip` / `Überspringen`). *Fix:* array of all known labels; the wait-for-render loop tries each.

12. **Lang-agnostic StoreKit dismiss** (`take_screenshots.sh::dismiss_review_prompt`)
    *Symptom:* StoreKit prompt button labels are system-localized (`Not Now` / `Nicht jetzt`); the modal also has a single-button and a post-star-tap two-button state. *Fix:* vertical sweep of `describe-ui --point` at a known x-center, tap the bottommost `AXButton` found.

13. **Tutor unavailability row in `info_browse`** (`Konjugieren/Utils/KillSwitches.swift::TutorDisplay`)
    *Symptom:* the screenshot host can't resolve Apple Intelligence as available (CLAUDE.md's iOS 26.3+ host-eligibility gate), so `InfoBrowseView` substitutes `TutorUnavailableRowView` for `TutorRowView` and both `info_browse` shots ship a status row reading "Apple Intelligence is being configured…" or "…isn't available on this device." Honest on a device, reads as a defect in a store listing. *Fix:* set the compile-time `TutorDisplay.tutorUnavailableRowEnabled` to `false` before the sweep, restore after (see *Flip the kill switches first*). The guard is on the `else if` branch only, so it can never suppress a working tutor. Observed reason on this host is `.modelNotReady`, not the `.deviceNotEligible` one might expect — both take the same branch, so the switch covers either.

14. **Tips and onboarding intruding on captures** (`Konjugieren/Utils/KillSwitches.swift::TipDisplay, OnboardingDisplay`)
    *Symptom:* TipKit renders "Try the Quiz" over `verb_browse` on a fresh install, and the first-launch onboarding cover auto-presents over whatever is being captured. *Fix:* set both compile-time switches `false` before the sweep, restore after (see *Flip the kill switches first*).

    These make workarounds #2 and #11 — the Skip-label interleave during `wait_for_render` — a **belt-and-braces safety net rather than the primary defense.** Keep them: they cost nothing when the cover never appears (the poll just doesn't find a Skip button), and they still cover the case where an operator forgets the switch. But the switch is the reliable mechanism, because the interleave is a race against presentation timing and the switch is not.

15. **Captures taken mid-animation** (`take_screenshots.sh::wait_for_stable_screen`)
    *Symptom:* the iPad cross-fades between tabs, and `tap_tab`'s fixed `sleep 0.7` sometimes
    lost the race, so `family_browse` and `settings` came out with the verb list ghosted
    through them. *Fix:* before every capture, compare successive screenshots and wait until
    the image stops changing.

    **The AX tree cannot answer this question.** `verb_browse_anchor` leaves the tree within
    0.3 s of the tap while the fade is still plainly visible, so an AX-based wait reports ready
    too early. Accessibility state answers "has the hierarchy changed"; a screenshot is graded
    on "has the image stopped moving".

    The tolerance is measured, not guessed: a static screen scores 0, the quiz screen scores
    7.5e6–1.6e7 because its cursor blinks and its timer ticks, and two different screens score
    1.8e10. `STABLE_PIXEL_TOLERANCE` sits at 1e8, in the empty space between.

    This check is worth keeping even though the specific races it caught are also fixed
    individually, because it is the only one of the fixes that is not screen-specific. Three
    distinct timing bugs produced wrong-but-plausible captures in a single day; two were
    fixable by waiting on the AX tree and the third was not.

16. **A booted simulator can have no Simulator *window*, which silently kills Cmd+K**
    (`prep_screenshot_sim.sh::ensure_simulator_window`, `take_screenshots.sh::set_keyboard_state`)
    *Symptom:* one `quiz_mid` cell captured with **no keyboard**, after three
    `AppleScript Cmd+K attempt N failed` lines and the 3× warning — whose two named causes
    were both false, the accessibility permission being granted and Simulator having come
    frontmost. *Cause:* `xcrun simctl boot` does not always make Simulator.app attach a
    window when Simulator is already running, and the per-language reboot introduced above
    is the usual way in. The device is then **booted but windowless**: `simctl` and `axe`
    keep working, because they talk to the device rather than the UI, so nothing else in the
    sweep notices — but `AXRaise of (first window whose title contains "iPad")` has nothing
    to raise and fails with `-1719 "Invalid index"`, indistinguishable from a permission
    failure. *Fix, in two places:* `prep_screenshot_sim.sh` checks for the window after its
    reboot and, if absent, quits and relaunches Simulator.app (on launch it attaches a
    window to every already-booted device); `set_keyboard_state` checks inside its
    existing 3× loop, before each AXRaise, and names the real cause. The driver deliberately
    does **not** recover — quitting Simulator mid-sweep is too blunt — so a windowless
    device still costs one reviewable screenshot; it just no longer sends you chasing
    permissions.

    **The window match must agree between the two files, and here that is not the obvious
    thing.** This repo's iPad sim is renamed, so its window is titled
    `Konjugieren iPad Screenshots – iOS 26.x` — which contains the family substring `iPad`
    that `set_keyboard_state` matches on, but *not* the `iPad Pro 13-inch (M4)` class
    label the driver takes on `--device`. The prep script therefore matches the family
    substring too. Match on the class label instead and prep would relaunch Simulator on
    every single run while the driver was perfectly happy.

    *Observed in Conjugar on 2026-07-26 and ported here the same day; not yet seen in
    Konjugieren, and the recovery branch has not been exercised end to end anywhere, because
    the windowless state proved intermittent and would not reproduce on demand.*

17. **Cmd+K is dead; the keyboard is now a two-state machine**
    (`take_screenshots.sh::set_keyboard_state, keyboard_state_is, toggle_hardware_keyboard,
    paste_into_quiz_field`)
    *Symptom (in Conjugar, 2026-08-01):* `quiz_mid` came out keyboard-less with
    `soft keyboard still not visible after Cmd+K` — the same visible defect as workaround
    #16, but with none of its causes: the accessibility permission was granted, Simulator
    came frontmost, and the window was there. *Cause:* on Xcode 26.3, Cmd+K — Simulator's
    **Toggle Software Keyboard** — no longer surfaces the keyboard while a hardware keyboard
    is attached. Clicking that menu item directly via AppleScript is equally inert, so it is
    not a keystroke-delivery problem. What governs the keyboard is
    **I/O ▸ Keyboard ▸ Connect Hardware Keyboard**: iOS shows the software keyboard for a
    focused field exactly when no hardware keyboard is attached, and unchecking it raises the
    keyboard instantly.
    *The trap that makes this more than a one-line fix:* every quiz answer is pasted with
    Cmd+V (workaround #5 — `axe type` has no keycodes for umlauts), and axe injects that
    combo as **hardware** key events, which the device **ignores while the hardware keyboard
    is detached**. So the two requirements are mutually exclusive at any instant: pasting
    needs it attached, photographing the keyboard needs it detached. Detaching does not
    disturb the field's contents, so the driver orders them — `set_keyboard_state hidden` →
    paste → `set_keyboard_state visible` → capture — and `nav_quiz_results`, which submits 30
    answers and never photographs a keyboard, holds `hidden` throughout. `set_keyboard_state`
    keeps #10's and #16's window / frontmost / 3× retry guards verbatim; it never reads the
    menu's checkmark (only readable while the menu is open) but clicks and then asks the
    screen, which is also what makes it idempotent across cells.
    *Second-order defect, fixed with it:* with the keyboard up, the driver's
    `tap_id quiz_answer_field` was tapping a field that **already had focus** (`QuizView`
    focuses it after Start), which raises iOS's **"Paste | AutoFill" edit callout** — it
    swallowed the Cmd+V *and* sat in the middle of the screenshot. The tap is gone from both
    quiz recipes, and `paste_into_quiz_field` now confirms the field actually holds the
    answer before moving on, falling back to tap / Cmd+A-replace only when it does not. In
    `nav_quiz_results` that check earns its keep differently: a silently missed paste there
    desynchronizes every later answer from its question.
    *Note on the empty-field read:* the field's `AXValue` reports the **placeholder** when
    empty, not `""` — so the check compares against the expected answer rather than testing
    for emptiness.
    *Status here: ported, not yet run.* Verified end to end in Conjugar (both directions of
    the state machine, on both devices); in Konjugieren it is syntax-checked and matched
    against this app's identifiers only. Shoot `--view quiz_mid` and look at the PNG before
    committing to a full sweep.

18. **A booted simulator can render pure black while every other signal says it is fine**
    (`take_screenshots.sh::ensure_simulator_app, assert_framebuffer_live`)
    *Symptom:* `xcrun simctl bootstatus -b` reports success, `axe describe-ui` returns a
    complete home-screen accessibility tree with icons — and every capture is a mean-0 black
    PNG, from both `axe screenshot` and `simctl io screenshot`. In the run where this was
    found, `simctl launch` also hung for 21 minutes against the same device.
    *Why it is dangerous:* `wait_for_render` polls the **accessibility tree**, which stays
    perfectly healthy throughout. Nothing in the driver's wait path can see this, so the sweep
    runs to completion, reports success, and writes a full set of black screenshots. A live AX
    tree proves the device is *running*, not that it is *rendering* — those are different
    claims, and only the pixels can settle the second one.
    *Fix:* `assert_framebuffer_live` captures a probe frame and requires `magick`'s `%[mean]`
    above 1 (a threshold, not `!= 0` — a nearly-black frame is just as dead, while a live
    dark-mode screen clears it easily on status-bar text alone). It retries 10× at 3 s, because
    a just-booted device legitimately renders black while SpringBoard comes up, then exits 2
    with a diagnostic. `ensure_simulator_app` launches Simulator.app when it is not running.
    Both are called from `ensure_booted`, and `main` runs a **preflight pass over every target
    device before the build**, so this fails in seconds rather than after a ~10-minute
    `build_app.sh`.
    *Cause never established — read this before chasing it.* Simulator.app being absent was the
    most visible anomaly, but **launching it did not clear the condition**, so the tempting
    "headless boot breaks rendering" story is a correlation that was never earned. Quitting and
    relaunching Simulator.app, `simctl shutdown all`, and `launchctl remove
    com.apple.CoreSimulator.CoreSimulatorService` all failed too. **Only a host reboot worked.**
    If you hit this, reboot rather than working down that list. A stray `screencapture`
    permission dialog was also sitting on the host and is worth dismissing first, since a modal
    there can stall host-side capture indefinitely.
    *Observed in Conjuguer on 2026-08-04; the guard is ported to all three apps. The failing
    state is not reproducible on demand, so the abort path was verified by pointing
    `assert_framebuffer_live` at a shut-down device (exits 2 with the diagnostic) and the pass
    path against a live one (returns in ~1 s).*

## Per-View Navigation Recipes

> **Tab coordinates re-measured 2026-07-26, and the iPad's are now per-language.** The
> long-inherited row (`355 / 441.5 / 523 / 587.75 / 667.25`) turned out to be exactly the
> English centers, to the decimal. German shifts every tab left by up to 20.5 pt, because the
> iPad's regular size class renders a top segmented bar that sizes each segment to its label,
> so a longer word displaces everything after it. The English numbers did still land inside
> every German tab, but "Info" cleared its right edge by only 16.75 pt, and that is the
> margin that disappears first if a label is ever retranslated. `tab_coords_for()` now takes
> `(device, lang)`.
>
> **The iPhone needs no such split**, and the reason is structural rather than lucky: the
> compact tab bar distributes items into equal-width slots, so "Settings" growing to
> "Einstellungen" changes the text without moving the slot center.
>
> Re-measure the iPad from the AXTree, where each tab is an `AXRadioButton`:
>
> ```bash
> axe describe-ui --udid <IPAD_UDID> \
>   | jq '[.. | objects | select(.role? == "AXRadioButton")] | .[] | {AXLabel, AXFrame}'
> ```
>
> Center = `x + w/2`. An off-center-but-working tap is the early warning that geometry drifted.
> The iPhone pill exposes no `AXRadioButton` children at all, so verify it the other way
> round: probe each coordinate and read back the label that answers:
>
> ```bash
> axe describe-ui --point "296.2,899.3" --udid <IPHONE_UDID> \
>   | jq -r '[.. | objects | select(.AXLabel? != null and .AXLabel != "") | .AXLabel]'
> ```

| # | View | Mode | Driver function | Notes |
|---|---|---|---|---|
| 1 | VerbBrowseView | dark | `nav_verb_browse` | Default landing; `wait_for_render verb_browse_anchor` (20s budget on iPad). |
| 2 | VerbView | light | `nav_verb_view` | `tap_id_first verb_row_werden`. |
| 3 | FamilyBrowseView | dark | `nav_family_browse` | `tap_tab families`; no scroll either device. |
| 4 | FamilyDetailView | light | `nav_family_detail` | `tap_tab families` → `tap_id_first family_row_strong`. |
| 5 | QuizView (mid) | dark | `nav_quiz_mid` | `tap_tab quiz` → `quiz_start_button` → `set_keyboard_state hidden` → paste fixture answer 0 → `set_keyboard_state visible`. Captured before submit (keyboard visible per spec). The field is not tapped — it is already focused, and tapping it raises an edit callout (workaround #17). |
| 6 | InfoBrowseView | light | `nav_info_browse` | `tap_tab info` → 117pt scroll on iPhone, 0 on iPad. |
| 7 | InfoView | dark | `nav_info_view` | `tap_tab info` → `verify_screen_loaded info_row_dedication` → 117pt scroll on iPhone → `tap_id_first info_row_praesens_indikativ` → `wait_for_id_absent info_row_dedication`. The trailing wait is required: the article is ~16,000 characters and takes about 2 s to lay out, far longer than `tap_id_first`'s 0.7 s settle. |
| 8 | ResultsView | light | `nav_quiz_results` | `tap_tab quiz` → `quiz_start_button` → 30× (paste + Return + sleep 0.3) → `dismiss_review_prompt` if needed → `verify_screen_loaded results_score`. |
| 9 | SettingsView | dark | `nav_settings` | `tap_tab settings`; no scroll either device. |

Tab-bar coordinates and per-view scroll values live in `tab_coords_for()` / `scroll_*_for()` in the driver. iPhone uses the bottom pill tab bar (y=899.3); iPad uses a top segmented tab bar (y=54).

## Recovery Guidance

### Don't Break These — Driver Anchor Dependencies

The driver depends on these app-side touchpoints. Renaming any one silently breaks the corresponding screen with no compile-time signal — the next sweep produces a wrong screenshot or `wait_for_render` times out.

| Touchpoint | Driver depends on | Source file |
|---|---|---|
| `Info.stableKey` field | `info_row_<stableKey>` identifier (specifically `info_row_praesens_indikativ`) | `Konjugieren/Models/Info.swift` |
| `Quiz.generateScreenshotFixture()` + `exportFixtureAnswers()` | DEBUG-gated 30-pair fixture; JSON written to `Documents/screenshot_fixture_answers.json` when launched with `-KONJUGIEREN_QUIZ_FIXTURE screenshot` | `Konjugieren/Models/QuizFixtures.swift` |
| `verb_browse_anchor` identifier | `wait_for_render` polls for it after every launch | `Konjugieren/Views/VerbBrowseView.swift` |
| `verb_row_<infinitiv>` identifiers | `tap_id_first verb_row_werden` for screen 2 | same file |
| `family_row_<rawValue>` identifiers | `tap_id_first family_row_strong` for screen 4 | `Konjugieren/Views/FamilyBrowseView.swift` |
| `info_row_<stableKey>` identifiers | `verify_screen_loaded info_row_dedication` (screen 6 settle); `tap_id_first info_row_praesens_indikativ` (screen 7) | `Konjugieren/Views/InfoBrowseView.swift` |
| `quiz_start_button`, `quiz_answer_field` identifiers | quiz nav for screens 5 and 8 | `Konjugieren/Views/QuizView.swift` |
| `results_score` identifier | `verify_screen_loaded results_score` after the 30-answer loop | `Konjugieren/Views/ResultsView.swift` |
| `TipDisplay.tipsEnabled`, `OnboardingDisplay.onboardingEnabled`, `TutorDisplay.tutorUnavailableRowEnabled` | Operator flips all three `false` pre-sweep; the `sed` recipes match the declaration text verbatim, so renaming a constant breaks the recipe silently | `Konjugieren/Utils/KillSwitches.swift` |
| `Tips.configure()` call site | `tipsEnabled` suppresses tips by *not configuring TipKit*; moving `Tips.configure()` out from behind that guard re-enables every tip app-wide | `Konjugieren/App/KonjugierenApp.swift` |

These were added in the Step-1 prep commits (`70850b3` and `66216b3`); see `git log` if you need historical context.

### Sim Runtime Drift

If the iOS 26.3 simulator runtime is replaced by 26.4+, the AXTree shape may shift slightly — especially for system-controlled surfaces like the StoreKit review prompt. Recreate the sims on the new runtime, re-verify workarounds #7 and #12 still match, and re-run a single test cell:

```bash
scripts/take_screenshots.sh --device "iPad Pro 13-inch (M4)" --lang en --view quiz_results
```

### Identifier Renames in App Code

Use the touchpoint table above as the rename checklist. After any identifier change:

```bash
grep -n "<old_identifier>" Konjugieren/
grep -n "<old_identifier>" scripts/take_screenshots.sh
```

Update both sides; re-run a single test cell to verify.

### Locale Shifts and New Languages

If a third app language ships:

1. Append the localized "Skip" label to `ONBOARDING_LABELS` in the driver.
2. Append the language code to `LANGS=( en de )` in the driver.
3. Add a corresponding `case` arm in `launch_with_lang()` for the locale string.
4. Re-run `--view quiz_results --lang <new-lang>` to verify `dismiss_review_prompt`'s sweep still finds the system buttons in the new language.

The vertical-sweep dismiss (workaround #12) is lang-agnostic by design, so step 4 should pass without further change.

### SwiftUI Version Bumps

A SwiftUI version that changes how `accessibilityIdentifier` propagates, or where `AXFrame` is reported, can break `tap_id_first` silently. After any major SwiftUI bump:

```bash
axe describe-ui --udid <UDID> | jq '[.. | objects | select(.AXUniqueId? == "verb_row_werden")][0]'
```

If `AXFrame` is missing or the structure has changed, `tap_id_first` needs a corresponding update.

### Re-running Individual Cells

Visual review will surface bad cells. Re-run any single one via the `--device` / `--lang` / `--view` filter flags (Quick Start). Each filter is independent; combine to narrow further.

## Maintenance Triggers

- **New conjugationgroup or family.** If the change alters which 9 views ship as App Store screenshots, update [`plans/screenshot.md`](../plans/screenshot.md) first; the driver's `VIEWS` array follows.
- **New device size class.** Add the device-class label to `DEVICES`, add a UDID arm to `udid_for()`, calibrate `tab_coords_for()` (top vs. bottom tab bar — iPad's regular size class uses a top segmented bar at y=54; iPhone's is a bottom pill bar at y=899.3), and verify the per-view scroll values still apply.
- **`axe` upstream fix for the iPad `--id` `typeMismatch` bug.** If a future `axe` release fixes the bug, `tap_id` can be simplified back to `axe tap --id` directly. The driver's `tap_id_first` is currently always-on; after upstream fix it can become iPad-only or be removed.

## Known Gotchas

- **Run `scripts/verify_store_media.sh` before every upload.** It walks a bundle (or the
  `~/Desktop/Final/Konjugieren` video folder) and asserts accepted dimensions, absence of
  alpha, and — for previews — duration bounds, H.264 level, stream count, frame rate, and
  audio bit rate. It grades in two tiers: **blocking** for things known to stop an upload
  (wrong dimensions, alpha, duration outside 15–30 s) and **advisory** for spec deviations
  this app has shipped anyway (Level 5.0/5.1, 125 kbps audio, a stray timecode track). None
  of it is visible in a screenshot review.
- **A valid screenshot size can still be the wrong size.** App Store Connect exposes one
  tile per device family, and which size it wants follows what the app shipped last time.
  Konjugieren's 6.9"/13" captures have matched its tiles so far; Conjuguer's 2.0 page
  offered only a 6.5" tile and rejected the same 1320 × 2868 size. Read the drop zone
  before building a bundle — see [`plans/screenshot.md`](../plans/screenshot.md).
- **TipKit popovers surface mid-sweep — now suppressible.** The "Try the Quiz" tip renders on `verb_browse` (sweep view #1) on any fresh install, and other tips can appear elsewhere depending on TipKit eligibility. An earlier revision of this playbook said the driver couldn't suppress these and told you to visually review instead; `TipDisplay.tipsEnabled` now handles it (see *Flip the kill switches first*). Visual review is still worth doing, but it is no longer the only defense.
- **Apple Intelligence Tutor surfaces are gated on Intel-Mac hosts, and this *does* affect the sweep.** Per CLAUDE.md, the Tutor row in InfoBrowseView, the `ErrorExplainerView` card in QuizView, and the Tutor page in OnboardingView don't render as live features on Intel-Mac simulators with iOS 26.3+. `info_browse` is one of the 9 target views, and `InfoBrowseView` doesn't simply omit the tutor when the model is unavailable — it substitutes `TutorUnavailableRowView`, which states the reason ("Apple Intelligence is being configured…" / "…isn't available on this device."). So both `info_browse` shots carry that row unless `TutorDisplay.tutorUnavailableRowEnabled` is set `false` (see *Flip the kill switches first* above). An earlier revision of this playbook claimed no target view was Tutor-gated; that was wrong.
- **The sweep is a rendering audit, and it will find things tests cannot.** The 2026-07-26 run
  caught the Regional Variety picker shipping four tofu boxes and a `North…` truncation, from
  the known iOS 26 emoji bug (`docs/emoji_assets.md`). That bug had been left alone for months
  on the correct reasoning that flags render fine on a physical device. But `SettingsView` is
  one of the nine captured screens and the sweep runs on the simulator, so "fine on device"
  stopped being sufficient. Fixing it meant pre-rendering 🇩🇪🇦🇹🇨🇭 as PNG assets and, because a
  segmented picker drops image attachments inside a `Text`, splitting the segments into
  word-or-image. Budget for the possibility that a sweep turns up app work, and look at all 36
  captures rather than spot-checking: 211 passing tests said nothing about any of this.
- **Quiz answers must be typed in ordinary orthography, not the mixed-case ablaut convention.**
  `Quiz.exportFixtureAnswers` writes `item.correctAnswer` straight from the conjugator, and the
  conjugator marks ablaut with capitals so the UI can highlight it: 22 of the 30 fixture answers
  carry them (`hAt`, `sAng`, `dACHte`, `gegANGen`, `IST geblIEben`).

  **The capitals are correct output, not a defect.** `IST` is exactly what the app's convention
  specifies, and nothing in the conjugator or the highlighting should be changed to remove it.
  The problem is narrower and entirely about the screenshot: the answer field depicts something
  a *user* typed, and no human types `IST geblieben`. Normalize on the way into the text field
  only. Josh flagged this on 2026-07-26; `version_3` was not re-shot for it.

  Lowercasing is the correct normalization, because in this convention the base form *is*
  lowercase and capitals are pure markup. It is safe for the whole fixture: no answer contains a
  legitimately capitalized word, the formal `Sie` imperative not being among the 30.

  **Do not do it with `tr '[:upper:]' '[:lower:]'`.** `tr` works on bytes, so it passes over
  every non-ASCII capital: `fÄhrt`, `lÄUft`, and `wEIẞ` would keep theirs, and capital ẞ
  (U+1E9E) needs a real Unicode mapping to reach ß. Normalize in Swift, where `.lowercased()`
  handles all of it, rather than in the shell.
- **Review-prompt cooldown is per-install.** `disable_review_prompt` pre-seeds `lastReviewPromptDate` for in-run prompts, but a manual screenshot capture of the StoreKit modal would still require uninstalling/reinstalling first.
- **iPad first-boot is ~70s on a fresh sim.** Data-migration plugins (keychain, gestalt, MobileSafari, locationd, preferences) initialize on first boot. Subsequent boots are ~22s. The driver's `WAIT_FOR_RENDER_BUDGET_S=20` accommodates the post-launch render poll, but the `xcrun simctl bootstatus -b` step itself can block for ~70s during that initial boot. Don't kill the sweep thinking it's hung — `bootstatus -b` is doing the right thing.
