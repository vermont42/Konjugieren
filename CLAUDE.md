# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Work journal (blog notes)

As you complete chunks of work in this repo, append a note to `docs/blog_notes.md`,
creating the file if it doesn't exist. Give each entry a `##` heading that includes the
date, `## <Title> (YYYY-MM-DD)`, with newest entries at the bottom. Write narrative
for a future reader (what was tried, what failed, why decisions changed), not a bare
changelog: Josh may eventually generate blog posts from these notes, and future Claude
sessions rely on them as dated project memory. When older docs conflict, the journal
shows which truth is current.

**Generating a blog post from these notes publishes under Josh's byline**, so
[`docs/english_writing_style.md`](docs/english_writing_style.md) governs the post even
where it does not govern the archive. The journal's own em dashes are a record of how
the entries were written, not permission to carry them forward. Strip them, and anything
else the style doc forbids, at generation time rather than by editing the archive.

## Version Control

**Commit directly to `main`. Do not create branches.** This is a solo project and the default
"branch before committing" reflex does not apply here. If you find yourself proposing a feature
branch, don't.

## No Release Before 2027

Consult [`docs/release.md`](docs/release.md) for information on the 2027 release.

Josh cannot release Konjugieren, Conjuguer, or Conjugar from his present MacBook until he replaces
it in 2027 (2026-11-10). Work accumulates on `main`. Do not sequence work around a near release, or
count on shipping a fix or a signal in order to learn from it. When work leaves a task for release
time, such as a privacy-policy line or an App Store Connect step, add it to `docs/release.md`.
Remove this section when the constraint lifts.

## Checking the Five-Hour Usage Window

If the need arises to check token usage in the five-hour window, consult
[`docs/usage.md`](docs/usage.md).

## Starting Headless `claude -p` Children

Two facts learned on 2026-12-10 while running the Unhobbling experiment
([`plans/unhobbling.md`](plans/unhobbling.md)) on Claude Code 2.1.341:

**A child inherits the parent session's `CLAUDE*` environment variables.** A session exports about
fifteen: its session ID, its scratchpad path (`CLAUDE_CODE_TMPDIR`), a child-session flag
(`CLAUDE_CODE_CHILD_SESSION`), an output-token cap, a messaging socket, and others. A `claude -p`
started from the Bash tool gets them all, so it runs in a context a session Josh starts from iTerm
never has. When the child should behave like an ordinary session, strip them, as
`ideation/unhobbling_data/tools/run_one.sh` does:

```bash
UNSETS=()
for v in $(compgen -e); do [[ "$v" == CLAUDE* ]] && UNSETS+=(-u "$v"); done
env "${UNSETS[@]}" claude -p …
```

Josh's `settings.json` re-adds the one he sets himself, `CLAUDE_CODE_TMPDIR`.
`verbdata/authored/run_wave.sh` does not strip them, which is harmless for its shards but worth
knowing.

**A transcript's `api-request-blob` records show what the model actually received.** A session's
JSONL under `~/.claude/projects/` holds, besides `assistant` and `user` records, copies of each API
request as sent. They replay earlier `tool_use` blocks under the same IDs, so a parser that counts
tool calls must read only `assistant` and `user` records, or it counts each call twice. The copies
are not verbatim: the harness rewrote every stored Bash command to begin
`cd <project dir> && `. That makes the blobs the place to check what reached the model, such as
whether a hook's output did.

## Build and Test Commands

This project uses the [`ios-build-verify`](https://github.com/vermont42/ios-build-verify) Claude Code skill for build and test. The scripts pipe `xcodebuild` through `xcbeautify` for concise output and tee raw output to `build.log` as a fallback. Per-project config lives in `.claude/ios-build-verify.config.sh` (committed — it holds only project facts, so a fresh clone builds without re-running the skill's `setup_project.sh`).

Future Claude Code sessions invoke `build_app.sh` / `run_tests.sh` via the skill's `scripts/` directory. Resolve the path once per session against the **marketplace clone** by running `export IBV_SCRIPTS=$(dirname "$(find ~/.claude/plugins/marketplaces -path '*ios-build-verify*' -name build_app.sh 2>/dev/null | head -1)")`, then invoke as `"$IBV_SCRIPTS/build_app.sh"`. Scoping `find` to `marketplaces/` (not all of `~/.claude`) is deliberate: the marketplace clone is a single git checkout that `claude plugin marketplace update` pulls to the latest release, so it has no version segment and yields exactly one match. The broader `~/.claude` glob also reaches the per-version `cache/ios-build-verify/<version>/` directories, which are shared across Josh's other apps (Calculator3, Conjuguer) and can pin older releases, so an unsorted `head -1` there could nondeterministically resolve to a stale version. See SKILL.md's "Resolving the script path" section for the full convention. For terminal use, `--only-testing "Target/Suite/method()"` filters to a single test. Two ways to write that path run zero tests and still report `Test Succeeded`: omitting the trailing `()` that Swift Testing requires on method names, and writing the `@Suite` display name where the path wants the **struct** name. `ConjugatorTests` is annotated `@Suite("Conjugator")`, and the filter wants `KonjugierenTests/ConjugatorTests/…`. The annotation is a display label, not an address. A filter that matches nothing is not an error, so read the run's test count rather than its exit status.

**The scheme's test action runs in English, region United States** (2026-11-29), whatever the
simulator's language, so a run on a German simulator needs no `-testLanguage` flag. Eight tests
assert English strings and fail by the dozen without it.

**Testing an unpublished change to the skill itself.** `ios-build-verify` is developed locally at `~/Desktop/workspace/ios-build-verify` but consumed from GitHub, so both the marketplace clone and the versioned cache hold the *published* code. To exercise local edits without cutting a release, point the variable at the dev repo — `export IBV_SCRIPTS=~/Desktop/workspace/ios-build-verify/skills/ios-build-verify/scripts` — and unset it to return to the published copy. `scripts/take_screenshots.sh` honors a pre-set `IBV_SCRIPTS` too, so one export covers both it and the commands above.

The skill also provides a verify half (launch the app, tap by accessibility identifier, screenshot, audit views). See its `SKILL.md` for the full operation surface.

### Verification configuration

| Setting | Value | Notes |
|---|---|---|
| `FIRST_SCREEN_ID` | `verb_browse_anchor` | On the verb-count `Text` in `VerbBrowseView.swift`. `launch_app.sh` polls for this identifier to confirm the app rendered. |
| `ONBOARDING_DISMISS_LABEL` | `Skip` | `launch_app.sh` interleaves a Skip-tap during wait-for-render so onboarding auto-dismisses. |
| `MAIN_TABS_COORDS` | per-project (5 tabs) | Calibrated via `measure_tab_pill.sh` (Pillow centroid detection); the shipped 3-tab defaults don't fit. Re-measure if tab-bar geometry changes. |

### Konjugieren's own simulators

Konjugieren has dedicated iOS 26.3 simulators (2026-11-24), freshly created from the device types
it always used, so layouts and tab coordinates hold. They let a Konjugieren session run beside a
Conjuguer or Conjugar session without colliding.

- **"Konjugieren iPhone 17"**, `A7B6ECD9-FE8D-4FF7-9D91-4368969D4F80`, the default target:
  `.claude/ios-build-verify.config.sh` sets `TARGET_SIM="${TARGET_SIM:-Konjugieren iPhone 17}"`.
  Raw `xcodebuild` takes `-destination 'platform=iOS Simulator,name=Konjugieren iPhone 17'`.
- **"Konjugieren iPad Pro 11"** (an iPad Pro 11-inch (M5)), `E44D6058-F7F8-451E-909F-B8EF8BD90CCA`.
  Prefix a script to use it: `TARGET_SIM="Konjugieren iPad Pro 11" "$IBV_SCRIPTS/launch_app.sh"`.
  `tap_tab.sh` uses the config's iPhone coordinates, so on the iPad tap by identifier (`tap_id.sh`)
  or by `describe_ui.sh` frames. Boot it only for an iPad check and shut it down afterward
  (`xcrun simctl shutdown E44D6058-F7F8-451E-909F-B8EF8BD90CCA`). On this Intel Mac its first
  screen takes longer than the config's 10-second `WAIT_FOR_RENDER_BUDGET_S`, so `launch_app.sh`
  can report that `verb_browse_anchor` never appeared while the app is in fact up. Confirm with
  `verify_screen_loaded.sh verb_browse_anchor` before treating it as a failure.
- **Never use** "Conjuguer iPhone 17", "Conjuguer iPad Pro 11", "Conjugar iPhone 17", or "Conjugar
  iPad Pro 11". Leave the plain "iPhone 17" and "iPad Pro 11-inch (M5)" to other work.
- **Name the UDID in every `simctl` command.** With several simulators booted, `simctl openurl
  booted` reaches the wrong one.
- **If a simulator hangs, ask Josh before restarting CoreSimulator** (`killall -9
  com.apple.CoreSimulator.CoreSimulatorService`), because that stops every simulator, the other
  apps' included.
- **A new device starts bare.** The iPhone was set up to match the plain iPhone 17 that preceded
  it: languages `en-US` then `de-US`, a connected hardware keyboard, and Konjugieren's notification
  permission allowed. Neither device is signed in to Game Center, and the plain one never was. The
  iPad has the languages and the app. Notification permission cannot be granted with `simctl
  privacy`, which has no notifications service: turn the Daily Reminder on in Settings, tap Allow,
  and turn it off again. A device's first launch after creation also outruns the render budget,
  while its accessibility tree warms up, so expect one failed `launch_app.sh` on a new device.

The App Store screenshot scripts (`scripts/take_screenshots.sh`, `scripts/prep_screenshot_sim.sh`)
choose their own capture devices, including "Konjugieren iPad Screenshots"; see
[`docs/screenshot_playbook.md`](docs/screenshot_playbook.md).

### App-specific friction: review-prompt UserDefaults accumulation

Konjugieren shows a custom "Enjoying Konjugieren?" review prompt gated by `promptActionCount` and `lastReviewPromptDate` cooldowns (see `Settings.swift`). On a simulator with accumulated UserDefaults (typical after exploratory testing), the prompt fires on launch and gates the AXTree, and `launch_app.sh` exits 5 with the modal-gating hint pointing at SKILL.md "Modal AXTree gating". Recovery: tap "Not Now" once (cooldown blocks subsequent prompts) or `xcrun simctl uninstall <UDID> biz.joshadams.Konjugieren` for a clean reset.

### App-specific friction: Apple Intelligence Tutor host-eligibility on iOS 26.3+

The Tutor row in `InfoBrowseView`, the `ErrorExplainerView` card in `QuizView`, and the Tutor page in `OnboardingView` are all gated on `Current.languageModelService.isAvailable`. The simulator delegates `SystemLanguageModel(guardrails:).availability` resolution to the host Mac via the `os-eligibility-domain.change.greymatter` gate. Earlier iOS 26.x simulator runtimes were permissive enough that Intel-Mac hosts could exercise these surfaces; iOS 26.3.1 tightened the gate, and Intel-Mac hosts now resolve to `.unavailable(.deviceNotEligible)`. The failure is silent: gated UI simply doesn't render, with no console error. Verify Tutor / ErrorExplainer / onboarding-Tutor flows on a real Apple-Intelligence-capable iPhone or an Apple Silicon Mac on macOS 26+. UI screenshots taken on this Intel host should not be used to evaluate any Tutor-gated surface.

### Reading an Xcode build log: what a build actually ran

**A build log is not a record of what that build ran.** Xcode's build log carries forward the tasks
of earlier builds whose results still stand. Under the log's **All** filter, an unchanged rebuild
lists a script phase, its output, and even a link step that did not execute. The **Recent** filter
shows only what this build did. The `.xcactivitylog` files under
`~/Library/Developer/Xcode/DerivedData/Konjugieren-*/Logs/Build/` hold the All view, so grepping
them (`gunzip -c … | LC_ALL=C tr '\r' '\n' | LC_ALL=C grep -a …`) has the same trap. To settle
whether a task ran, compare the timestamps of its outputs on disk with the build's time, and print
dates with times (`stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S"`), since a bare time of day misleads across
days. Learned on 2026-11-12.

**If computer use cannot take screenshots** ("CU display unavailable", with the only display
reported as "not primary"), reboot.

### SwiftLint

`.swiftlint.yml` combines the configs of Conjugar and Conjuguer: Conjuguer's opt-in rules, plus every
rule either app disables. `KonjugierenTests/.swiftlint.yml` merges over it to allow `force_cast` and
`force_try`. The app target's **Run SwiftLint** phase lints the whole repo on every build, which is
why that target sets `ENABLE_USER_SCRIPT_SANDBOXING = NO`: a sandboxed script phase may read only
its declared inputs. Keep the tree at zero warnings. Run `swiftlint` from the repo root to check.

**SwiftLint ≥ 0.65.1** (Homebrew). 0.52.3 could not parse Swift 6 syntax and misfired on switch
expressions and test `init()`s.

**`swiftlint --fix` is not type-aware, so build and run the tests after it.** On 2026-11-24 it
broke three things that a plain lint run would not show. `empty_count` turned a tuple field named
`count` into `.isEmpty`. `redundant_nil_coalescing` stripped `?? nil` from a lookup into a
dictionary of optionals, where it flattens `Stem??`. And 0.52.3 stripped the type from a TipKit
`@Parameter` property, which the macro needs.

**Ten functions keep a `// swiftlint:disable:this function_default_parameter_at_end`** on their
first defaulted parameter, because `using generator: inout some RandomNumberGenerator` goes last,
as in the standard library's `shuffled(using:)`. 0.65.1 reports this rule on that parameter's line,
not on the `func` line.

### Diagnostic fallback (raw xcodebuild)

When `xcbeautify`'s lossy filter drops an early-stage error or you need raw `xcodebuild` output:

```bash
xcodebuild -project Konjugieren.xcodeproj -scheme Konjugieren -destination 'platform=iOS Simulator,name=Konjugieren iPhone 17' build

xcodebuild -project Konjugieren.xcodeproj -scheme Konjugieren -destination 'platform=iOS Simulator,name=Konjugieren iPhone 17' -parallel-testing-enabled NO test -only-testing:KonjugierenTests/ConjugatorTests/perfektpartizip\(\)
```

`build.log` (gitignored) preserves raw output from the last skill-script invocation; `grep -B2 -A20 'error:' build.log` is the deepest fallback for surfacing errors.

### Secrets Configuration

The TelemetryDeck app ID is stored in `Konjugieren/Secrets.xcconfig`, which is gitignored. To set up a fresh clone:

1. Copy `Konjugieren/Secrets.example.xcconfig` to `Konjugieren/Secrets.xcconfig`
2. Fill in the `TELEMETRY_DECK_APP_ID` value

If the app ID is empty (or `Secrets.xcconfig` is missing), analytics silently disables: the app builds and runs normally without it.

### App Store Screenshot Workflow

The 36 App Store screenshots are captured by `scripts/take_screenshots.sh`. See [`docs/screenshot_playbook.md`](docs/screenshot_playbook.md) for setup, the driver flag surface, and recovery guidance.

## Test Suite

Unit tests use Swift Testing and live in `KonjugierenTests/`. Conventions for *writing* them
(Foundation imports, parameterized tests, `.serialized`, `@MainActor` on nested suites, the
mixed-case expectation convention) are in [`KonjugierenTests/CLAUDE.md`](KonjugierenTests/CLAUDE.md),
which loads when working in that folder.

### Environment-gated harnesses

Some suites in `KonjugierenTests/Utils/` are not tests but harnesses: they drive app code over the
whole corpus and write a file. `VerbClassificationTests` (classify-and-verify, see
[`docs/verb_classification.md`](docs/verb_classification.md)) and `VerbExportTests` (every verb's
page as JSON, for `scripts/generate_verb_pdf.py`; gated on `KONJUGIEREN_EXPORT_OUT` since
2026-11-12, when it was 200 of the suite's 215 seconds) are the current ones. Each takes its
paths from the environment and is gated with
`.enabled(if: ProcessInfo.processInfo.environment["KONJUGIEREN_…"] != nil)`, so an ordinary
`run_tests.sh` neither writes files nor pays its cost. Follow that convention for new ones, or
prefer a host tool, as below.

`corpus/working/forms.json`, the conjugation → infinitive map the Python pipelines read, no
longer comes from a harness. `scripts/write_forms_json.sh` builds `ConjugationMapTool`, the macOS
target that also writes the app's bundled conjugation map, and runs it. It fails loudly where the
retired `CorpusFormsDumpTests` could succeed while writing nothing. See
[`docs/feature_architecture.md`](docs/feature_architecture.md) § Conjugation Map.

**`xcodebuild` forwards a host environment variable into the simulator only when it is named
`TEST_RUNNER_<NAME>`**, stripping the prefix on the way in. Setting the bare name leaves the gate
false and the suite skips. Green, silent, nothing written:

```bash
TEST_RUNNER_KONJUGIEREN_CLASSIFY_IN="$PWD/verbdata/candidates.json" \
xcodebuild … -only-testing:KonjugierenTests/VerbClassificationTests
```

This is the third way a test run reports success while doing nothing, alongside the two
`--only-testing` path mistakes above. For any gated, filtered, file-writing suite, the check that
actually settles it is whether the output file exists and holds plausible contents.

## Architecture Overview

Konjugieren is an iOS app for learning German verb conjugations. It conjugates 3,572 verbs across all German conjugationgroups ("tenses" in ordinary (and incorrect) parlance), and the corpus is still growing; see [`docs/roadmap.md`](docs/roadmap.md). Konjugieren uses SwiftUI for its user interface.

## About the Human Developer

Josh Adams (pronouns: he/him/his) is the human developer of Konjugieren. He is an iOS-app developer, from New England but based near San Francisco, California. He also created Conjuguer (French), Conjugar (Spanish), and RaceRunner, all available in the iOS App Store. When thinking or speaking about him, say "he" or "Josh", not "they" or "the developer".

Josh created Konjugieren as a tribute to his grandfather, Clifford August Schmiesing (1904–1944), who was born in Minster, Ohio, a town where German was the language of daily life. Cliff served as an Army doctor in World War II and died in Oran, Algeria. The dedication in the app tells his story.

Josh explicitly identifies with a Weltanschauung of curiosity and delight at seeing connections, especially etymological, historical, and cross-domain links. He appreciates when Claude traces roots, surfaces unexpected cognates, and makes the invisible threads between concepts visible. This isn't just tolerance of tangents; it's a shared value. Lean into it when the work naturally surfaces something worth connecting.

## About Claude Code, the Other Developer

The Claude Code mascot is **Clawd** 🦀, a small, pixelated, crab-like character introduced in late 2025. When referring to Claude Code in informal contexts or celebrating a successful collaboration, use the crab emoji. Example: 🧠🤜🤛🦀 (human-AI fist bump).

## Project Structure

See [`docs/project_structure.md`](docs/project_structure.md) for the full annotated directory tree.

**Cache maintenance:** When you add, remove, or rename a source file, update `docs/project_structure.md` to match. This doc is a cache. Future contexts rely on it to orient quickly, so staleness has a real cost. The two staleness modes are not equally bad: a *missing* entry costs a session one `find`, because it sees the gap and reads the file, while a *wrong* entry gets believed. Prioritize renames and repurposed files.

## Prompts, Plans, and Documents

Three folders hold the project's prose, sorted by who wrote a file and what it is for:

- **`prompts/`**: what Josh writes to get Claude to do something.
- **`plans/`**: what Claude writes to get another session to do something. Orchestrator plans,
  subagent briefs, handoffs, and resume prompts all count. So do prompts Claude writes for
  another tool, such as an image generator or Claude in Chrome, and a file Josh began that Claude
  has mostly written since and that still has work to do.
- **`docs/`**: Claude's output that holds information and is not a plan: research, audits,
  playbooks, and reference guides.

The reason is how Josh finds files. He often does not remember a filename, only that he wrote a
prompt, or that Claude wrote a plan, about some subject. So authorship decides the folder, and
when a file fits two folders, choose the one where he would look first. A review sheet that a
plan's phase generates stays in `plans/` beside that plan.

Save a new file by this rule and list it in `docs/project_structure.md`, whose one-line
descriptions are what make a file findable by subject. When a file moves, update the references
to it, and in `docs/blog_notes.md` retarget link targets only, leaving the words as written.
Decided 2026-11-16.

## File Naming

**Name files and directories in snake_case, not kebab-case**: `verb_sources.md`, not
`verb-sources.md`. Josh prefers it, and since 2026-11-16 everything in `docs/`, `plans/`,
`prompts/`, and `verbdata/` follows it, including the working files that scripts there generate.
A script that builds a filename at runtime must build it in snake_case too.

**Do not repeat in a filename what the folder already says.** A file in `plans/` is a plan and a
file in `prompts/` is a prompt, so neither word belongs in the name: `plans/screenshot.md`, not
`plans/screenshot-plan.md`. If dropping the word leaves a name that no longer identifies the
file, name it for its subject instead, as `plans/example_authoring.md` was.

Some names are not ours to choose. Swift source files are named for their type. A name that a
tool dictates, such as `.claude/ios-build-verify.config.sh` or the files of an installed skill,
stays as the tool wants it. A downloaded file keeps its publisher's name, as
`verbdata/kaikki.org-dictionary-German-by-pos-verb.jsonl` does.

**Before renaming a file, search `~/Desktop/workspace/Blog` for GitHub URLs that point at it**,
and stop to ask Josh if a published post links to it, because the link breaks when the rename is
pushed. A link in an old email is not a reason to stop. Josh's ruling of 2026-11-16: a recipient
who has not opened the file by now is not going to.

```bash
grep -rnoE "github\.com/vermont42/Konjugieren/(blob|tree|raw)/[A-Za-z0-9_./-]+" ~/Desktop/workspace/Blog/_posts | sort -u
```

Run that search bare, and first confirm it can find a link it should find. On 2026-11-16 the same
search wrapped as `timeout 40 grep … 2>/dev/null` printed nothing, because `timeout` is not
installed on this Mac and the error went to `/dev/null`. The silence was read as "no links", and
the push that followed broke two links in a published post. An empty result from a command whose
errors are discarded proves nothing.

**To rename or move a file, use `scripts/rename_files.py`**, which also repairs the references:
Markdown link targets, written-out paths, and bare names. Its docstring lists what it cannot see.

## Documentation Consistency: `scripts/check_docs.py`

Run it after any change to the corpus, the test suite, or the docs:

```bash
python3 scripts/check_docs.py
```

It asserts the claims this repo's documentation makes that a machine can settle: corpus, ablaut-group, and test counts in the four cache files (`README.md`, `CLAUDE.md`, `docs/description.md`, `docs/project_structure.md`); every relative Markdown link resolving; commit hashes cited in `roadmap.md`; the CC BY-SA invariant that kaikki-derived verbs shipping implies `creditsText` crediting kaikki; every `AnalyticsName`, `ParameterKey`, and `AnalyticsSource` case named in `feature_architecture.md` § Analytics; `etymology_pipeline.md` not claiming completeness while coverage is short; and each language of `description.md` and of every version in `release_notes.txt` fitting App Store Connect's 4,000 characters.

Two design rules govern extending it, and both were learned by getting them wrong on the first run:

- **Caches assert, journals narrate.** Count checks are scoped by *file*, never repo-wide. `blog_notes.md` is supposed to say 990 in an entry written when the corpus held 990, and `roadmap.md` records "3,383 → 3,572" as history. Adding a file to `CACHE_FILES` is a promise that it makes no historical claims.
- **A count is checkable only if its subject is unambiguous.** "3,572 verbs" is, because the app has one corpus. "~25 test functions" is not: it is scoped to `ConjugatorTests.swift`, and the checker skips lines naming a `.swift` file for exactly that reason.

The script exists because prose asking to be re-read does not get re-read. `docs/verb_sources.md` § "Verify counts, do not trust them" asked politely for five days while four claim sites went stale, `docs/description.md` among them, which means the App Store shipped a wrong verb count twice.

## Xcode Project Organization: Folders, Not Groups

This project uses **folder references** (the modern Xcode default) rather than the legacy flat-group structure. The filesystem directory hierarchy *is* the project hierarchy; Xcode mirrors it automatically. Consequences:

- **Adding a file** to the correct filesystem directory is sufficient. There is no need to manually edit `Konjugieren.xcodeproj/project.pbxproj` to register new files.
- **Do not** use `PBXGroup`/`PBXFileReference` manipulation scripts or worry about stale `.pbxproj` entries when creating or moving files.

## Memory Feature

Do not save facts to Claude Code's memory system. If a fact from the conversation seems worth preserving across sessions, inform Josh and propose a location inside the project, typically CLAUDE.md or a doc under `docs/`, so it lives in git alongside the code. Josh's reasoning: for a solo developer, project-stored facts are more visible, reviewable in diffs, and backed up by GitHub.

## Comments

### Shipping code

Code should be well-written and therefore self-explanatory. Explanatory and MARK comments result in clutter and increased maintenance burden. Only use comments for the following purposes:

* File headers
* TODOs
* Hacks or workarounds
* A non-obvious *why* that the code cannot state: a linguistic rule, an Apple-framework
  constraint, or a decision whose alternatives look equally reasonable from the call site.
  `Conjugator.needsEpentheticE` is the model: the code says which letters trigger the rule,
  and the comment says why a Dehnungs-h does not.

When reviewing code, do not flag these types of comments.

### Scripts, harnesses, and one-off tooling

`verbdata/*.py`, `scripts/*`, the `ConjugationMapTool` target, and test-target harnesses such as
`KonjugierenTests/Utils/VerbClassificationTests.swift` are held to a **more permissive**
standard. Comment them generously.

The reason is that such a file's correctness usually rests on facts outside itself (the shape
of an external dataset, a quirk of `xcodebuild`, an orthographic convention in `AblautGroups.xml`),
and those facts are not recoverable by reading the code. A future session that cannot see the
reasoning will re-derive it wrongly, which has already happened in this repo. Prefer:

* A file-header block stating what the file consumes, what it produces, and how to run it.
* A note at each decision that encodes an external fact, especially one discovered by debugging.
  "Only the probe's head is trustworthy, because the ending depends on the replacement's final
  letter" is worth more than the four lines it describes.
* Docstrings and `///` on non-obvious helpers, even private ones.

Do not extend this permission to shipping app code under `Konjugieren/`, `KonjugierenWidget/`,
or `Shared/`.

To sweep the comments that accumulate anyway, follow
[`plans/comment_sweep.md`](plans/comment_sweep.md), the one sweep plan for all three apps.

## English Writing Conventions

When writing or editing any English text (localization strings, documentation, comments), consult [`docs/english_writing_style.md`](docs/english_writing_style.md).

**No em dashes between independent clauses.** Going forward, generated prose must never use an
em dash to separate two clauses that each contain a subject and a predicate. Starting a new
sentence is usually best. Less often, a semicolon is appropriate. This rule holds in
`docs/blog_notes.md` entries, commit messages, and chat replies as much as in shipped text, and it
does not relax the style doc's broader ban on em dashes in other positions.

## Grep on long-line files

Never treat grep silence as absence on long-line files: if `grep -c` > 0 while `grep -n` shows nothing, verify via `Read` with an offset. The Bash-tool cause was fixed on 2026-06-11; history and recovery recipe are in [`docs/grep_gotchas.md`](docs/grep_gotchas.md). The **Grep tool** still truncates long matched lines to `[Omitted long matching line]`; see "Searching Within Localizable.xcstrings" below.

## Swift Coding Conventions

### Avoid Force-Unwrapping

In production code, use the nil-coalescing operator (`??`) with an appropriate fallback rather than force-unwrapping (`!`). If the nature of the fallback is non-obvious, ask Josh.

```swift
// Prefer this
static var random: String {
  allCases.randomElement()?.rawValue ?? fallback
}

// Avoid this
static var random: String {
  allCases.randomElement()!.rawValue
}
```

This rule does not apply in unit tests, where force-unwrapping is, by convention, acceptable.

### Switch Statement Formatting

Place code executed in switch cases on separate lines from the case label. This aids both reading and debugging.

```swift
// Prefer this
switch setting {
case .optionA:
  return L.Setting.optionA
case .optionB:
  return L.Setting.optionB
}

// Avoid this
switch setting {
case .optionA: return L.Setting.optionA
case .optionB: return L.Setting.optionB
}
```

### Single Space After Commas

Use a single space after each comma in argument lists. Do not column-align argument names with extra padding. Alignment churns diffs unnecessarily when a name changes.

```swift
// Prefer this
Info(stableKey: "dedication", heading: L.Info.dedicationHeading)
Info(stableKey: "verb_history", heading: L.Info.verbHistoryHeading)

// Avoid this
Info(stableKey: "dedication",   heading: L.Info.dedicationHeading)
Info(stableKey: "verb_history", heading: L.Info.verbHistoryHeading)
```

### One Enum Case Per Line

Declare each enum case on its own line. Do not combine multiple cases with commas.

```swift
// Prefer this
enum Foo {
  case qux
  case baz
}

// Avoid this
enum Foo {
  case qux, baz
}
```

### Alphabetize Enum Cases

Declare enum cases in alphabetical order. This makes it easy to find cases in large enums and ensures a consistent ordering convention.

Exception: Enums whose case order carries semantic meaning (lifecycle states, linguistic conventions, UI display order) may retain their natural ordering. Add a comment like `// Semantic ordering: <reason>` above such enums.

### @ViewBuilder Has No Child Limit

The old 10-child `@ViewBuilder` limit was removed in Swift 5.9 via variadic generics. Do not wrap children in `Group {}` to work around a limit that no longer exists.

## Swift 6 and Default Main-Actor Isolation

The project uses **Swift 6** (`SWIFT_VERSION = 6.0`) with **`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`** (an Xcode 26 / Swift 6.2 setting). This means every type in the app module defaults to `@MainActor` unless explicitly opted out. Key consequences:

### Pure Functions Need `nonisolated`

Static or instance methods that perform pure computation (no UI, no `@MainActor`-isolated dependencies) must be marked `nonisolated`. Otherwise, nonisolated callers (including test code) cannot invoke them.

```swift
enum TimeFormatter {
  // Pure math: explicitly nonisolated
  nonisolated static func formatIntTime(_ time: Int) -> String { ... }
}
```

### Nonisolated Protocol Conformances

Some protocols (e.g., TipKit's `Tip`) declare their properties as `nonisolated`. Because `L.*` accessors use `String(localized:)` (which is `@MainActor` via `Bundle.main`), you cannot call `L.*` from nonisolated protocol properties. Instead, use `LocalizedStringKey` string literals:

```swift
// Correct: string literal becomes LocalizedStringKey, resolved at render time
var title: Text { Text("Tips.tryQuizTitle") }

// Wrong: L.Tips.tryQuizTitle is @MainActor, but Tip.title is nonisolated
var title: Text { Text(L.Tips.tryQuizTitle) }
```

### Test Suites Need `@MainActor`

Including nested `@Suite` structs, which do not inherit it. Details in [`KonjugierenTests/CLAUDE.md`](KonjugierenTests/CLAUDE.md).

## Terminology

See [`docs/terminology.md`](docs/terminology.md) for conjugationgroup definitions, tense/mood/voice distinctions, and the full conjugationgroup table. Key rule: avoid using "tense" to describe conjugationgroups.

### Prefer "Conjugation" Over "Form"

When referring to a specific inflected verb in English text, use "conjugation" rather than "form." Example: "every conjugation of every verb," not "every form of every verb."

## Writing Conjugationgroup Articles

These are instructions for writing a description (e.g., `perfektpartizipText`) for a new conjugationgroup. See [`docs/conjugationgroup_text.md`](docs/conjugationgroup_text.md) for:

- Literary source URLs (Goethe, Kafka, Mann - German and English)
- Old High German text references (Hildebrandslied, Tatian)
- Rich-text markup conventions
- Article structure template
- Content guidelines and verification steps

When asked to create a new conjugationgroup article (e.g., "Please create präsensIndikativText, English only"), consult that template file.

## Adding Verbs

See [`docs/adding_verbs.md`](docs/adding_verbs.md) for the complete verb-addition guide, including XML formats, the ablaut system, verb families, and lessons learned.

**Expanding the corpus is a sequenced, multi-session project. Start at
[`docs/roadmap.md`](docs/roadmap.md)**, which gives the order, what gates what, and the prompt to
hand a fresh session for each step. Do not start importing verbs without reading it: two model
passes must land first, and the order between them matters.

## Dependency Injection

Dependencies live on the global `@MainActor var Current` world in `Models/World.swift`
(`Current.settings`, `Current.analytics`, …). `World.chooseWorld()` picks the `*Real`
implementations on device and simulator, and fakes, dummies, and spies under unit tests.

## Settings System

Settings are managed by `Settings.swift`, an `@Observable` class that persists to UserDefaults via
`GetterSetter`. To add one, follow an existing setting through `Settings.swift` (its `restore`
overloads cover enum, `Bool`, `Int`, and `Date?` storage), `L.swift`, `Localizable.xcstrings`, and
`SettingsView.swift`.

### Setting Description Consistency

Setting descriptions in `Localizable.xcstrings` should begin with "This setting determines..." to maintain consistency across all settings.

## Feature Architecture

See [`docs/feature_architecture.md`](docs/feature_architecture.md) for architecture details on the Quiz, Game Center, Info, and Deeplink systems.

## On-Device Tool Design

See [`docs/on_device_tool_design.md`](docs/on_device_tool_design.md) for lessons learned from implementing Foundation Models `Tool` conformances. Key rule: minimize what the model must decide. Push complexity into tool code, not the tool schema.

## Control Center Controls

See [`docs/control_center_controls.md`](docs/control_center_controls.md) for iOS 18+ constraints on `openAppWhenRun` and `OpenURLIntent` from widget extensions, plus the `Shared/` dual-target pattern that makes ControlWidget intents actually open the app.

## Localization System

Type-safe accessors in `L.swift` (`L.Feature.purpose`) are backed by keys of the same shape
(`Feature.purpose`) in `Konjugieren/Assets/Localizable.xcstrings`. A new string needs both.

### Editing Localizable.xcstrings Safely

**The Edit tool is safe on `.xcstrings` values, ASCII quotes included** (2026-12-10). Through
2026 it showed JSON's `\"` as a bare `"` and wrote it back unescaped, and this section told
sessions to edit quotes with Python instead. By Claude Code 2.1.341, Read shows the raw escapes
and Edit writes what its `old_string` and `new_string` say. A probe that day added, removed, and
edited beside `\"`, `\n`, and `\\` in all five of the three apps' catalogs, long lines included,
and every file parsed with only the intended value changed. Copy `old_string` from Read's output,
escapes and all.

**Validation:** After every `.xcstrings` edit (regardless of tool used), validate JSON integrity before building:

```bash
python3 -c "import json; json.load(open('Konjugieren/Assets/Localizable.xcstrings'))"
```

**Never round-trip the file through `json.load` + `json.dump`.** Edit suits *replacing* text in a
value. When *adding* whole entries, the instinct is to parse the file, mutate the dict, and dump it
back. Doing so rewrites all ~5,400 lines: Xcode writes `"key" : value` (space before the colon) and
`json.dump` writes `"key": value`, so the whole file churns without a single value changing.

Add entries as **raw text** instead, rendered in Xcode's exact format and spliced at an anchor:

```python
entry = (
    '    "PIEMeaning.durch" : {\n'
    '      "extractionState" : "manual",\n'
    '      "localizations" : {\n'
    '        "de" : {\n'
    '          "stringUnit" : {\n'
    '            "state" : "translated",\n'
    '            "value" : "hinübergehen, durchqueren"\n'
    '          }\n'
    '        },\n'
    '        "en" : { ... }\n'
    '      }\n'
    '    },\n'
)
anchor = '    "PIEMeaning.ein" : {'      # the key this one sorts before
assert text.count(anchor) == 1           # never splice on an ambiguous anchor
text = text.replace(anchor, entry + anchor)
```

Reading the file with `json.load` is always safe; only writing it back is not. Parsing to *read*
existing values and emitting raw text to *write* is the combination that works.

**`git diff --stat` is the check that catches this**, and it catches it in a way JSON validation
cannot: the round-tripped file is perfectly valid JSON. A correct addition shows insertions and
**zero deletions**. Any deletions mean existing entries were reformatted, so revert and retry.

### Searching Within Localizable.xcstrings

Each localization value in `Localizable.xcstrings` occupies a single very long JSON line. Grep matches against these lines are truncated to `[Omitted long matching line]`, making Grep results useless for inspecting content. Instead:

1. **To find which key contains a phrase:** Use Grep to get the line number, then use Read with an offset to view that line.
2. **To find and replace text:** Use Python via Bash. Use a unique nearby string as an anchor to target the correct language section (e.g., a German word like `könnte bedeuten` to distinguish `de` from `en`).

### Rich Text Markup in Localizable.xcstrings

Long-form Info text (like `verbHistoryText`, `dedicationText`, `creditsText`) uses a custom markup system. The markup is parsed by `StringExtensions.swift` and rendered by `RichTextView.swift`:

| Marker | Purpose | Example |
|--------|---------|---------|
| `` ` `` | Section headings (rendered larger/styled) | `` `Von Sternenstaub zur Sprache` `` |
| `~` | Bold/emphasis | `~Homo sapiens~`, `~ablaut~` |
| `$...$` | Ablaut highlighting (uppercase = changed vowel) | `$sAng$`, `$gesUngen$`, `$kÄme$` |
| `‡...‡` | Clickable URLs | `‡https://github.com/vermont42/Konjugieren‡` |
| `^...^` | Emoji rendered via a custom image asset (falls back to the literal glyph) | `^🏴󠁧󠁢󠁥󠁮󠁧󠁿^`, `^🐎^` |
| 🇩🇪 | Bullet points in lists | `🇩🇪 ~Imperfektiv~: andauernde Handlung` |

Other emoji are sometimes appropriate for bullet lists. For example, 🏴󠁧󠁢󠁥󠁮󠁧󠁿 should precede an English bullet item, and 🐎 should precede a Proto-Indo-European bullet item.

**Headings concatenate directly: no preceding newline.** `RichTextView` adds its own top/bottom spacing around backtick-delimited headings. Inserting `\n` or `\n\n` before a heading produces a visible extra blank line in the rendered view on top of the parser's built-in margin. Match the surrounding convention: sections run `"…end of paragraph.\`Next Heading\`\nFirst line…"` with no whitespace before the opening backtick. Before inserting a new section into a long-form Info text, scan the existing headings with `re.finditer(r'\`[^\`]+\`', value)` in Python to confirm the article's convention, since raw JSON hides the rendered spacing.

### Relocalization Workflow

When the English version of a long text is edited, the German version must be relocalized:

1. **Translate the prose** while maintaining natural German flow
2. **Preserve all markup** in equivalent positions
3. **Do NOT localize**:
   - English example words with translations: `(sing, $sAng$, $sUng$)`
   - God names: Wōðanaz, Þunaraz, Wōden, Óðinn, Þórr, Týr, etc.
   - Reconstructed PIE forms: `*bʰer-`, `*e-`, `*dō-`
   - Latin scholarly terms used in context: ~Germani~, ~comitatus~, ~limes~, ~kurgans~
4. **Match heading structure** exactly between languages

### Widget Localization (WidgetL)

The widget extension has its **own** string catalog, `KonjugierenWidget/Localizable.xcstrings`,
and its own accessor enum, `WidgetL`; see [`KonjugierenWidget/CLAUDE.md`](KonjugierenWidget/CLAUDE.md).
Strings used by `Shared/` intents (`OpenQuizIntent`, `OpenRandomVerbIntent`) compile into both
targets, so their keys must live in **both** catalogs.

## VoiceOver and Mixed-Language Pronunciation

See [`docs/voiceover.md`](docs/voiceover.md) for VoiceOver pronunciation patterns, workarounds, and per-screen strategy. Key constraint: per-child `.environment(\.locale)` does NOT work inside `NavigationLink` or `Button`. Use programmatic `NavigationPath` navigation instead.

## On the Moral Underpinnings of Anthropic Models
- Constitution co-authored by Amanda Askell and Joe Carlsmith
- Contributors included Father Brendan McGuire (CS/Math, Los Altos) and Bishop Paul Tighe (Roman curia, moral theology)
- Virtue ethics was chosen deliberately over deontological rules